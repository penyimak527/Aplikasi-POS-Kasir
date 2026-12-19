import 'dart:ffi';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';

import 'seed_contoh.dart';
import 'package:pos_kasir/features/laporan/report_export.dart';
import 'package:pos_kasir/features/laporan/report_service.dart';
import 'package:pos_kasir/features/menu/backup_service.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedContoh(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<Product> produkByNama(String nama) async {
    final products = await db.select(db.products).get();
    return products.firstWhere((p) => p.nama == nama);
  }

  Future<int> jualRoti({int jumlah = 2, int diskon = 0}) async {
    final roti = await produkByNama('Roti Coklat');
    return db.createSale(
      items: [
        SaleItemInput(
          productId: roti.id,
          nama: roti.nama,
          harga: roti.hargaJual,
          jumlah: jumlah.toDouble(),
        ),
      ],
      diskon: diskon,
      metode: 'tunai',
      uangDiterima: 100000,
    );
  }

  group('snapshot harga modal (skema v3)', () {
    test('sale_items menyimpan harga modal saat penjualan', () async {
      final saleId = await jualRoti(jumlah: 2);
      final items = await db.getSaleItems(saleId);
      expect(items.length, 1);
      // Roti Coklat: harga modal 3000 (seed).
      expect(items.first.hargaModal, 3000);
      expect(items.first.hargaSnapshot, 5000);
    });

    test('snapshot harga modal tidak berubah saat harga produk diedit',
        () async {
      final saleId = await jualRoti(jumlah: 1);
      final roti = await produkByNama('Roti Coklat');
      await db.updateProduct(
        roti.id,
        const ProductsCompanion(hargaModal: Value(4000)),
      );
      final items = await db.getSaleItems(saleId);
      expect(items.first.hargaModal, 3000);
    });
  });

  group('rentang periode', () {
    test('hari ini, bulan ini, tahun ini, dan kustom', () {
      final sekarang = DateTime(2026, 11, 20, 10, 30); // Jumat
      final hari = rentangPeriode(PeriodeLaporan.hariIni, sekarang: sekarang);
      expect(hari.mulai, DateTime(2026, 11, 20));
      expect(hari.akhir.day, 20);

      final minggu = rentangPeriode(
        PeriodeLaporan.mingguIni,
        sekarang: sekarang,
      );
      expect(minggu.mulai, DateTime(2026, 11, 16)); // Senin

      final bulan = rentangPeriode(
        PeriodeLaporan.bulanIni,
        sekarang: sekarang,
      );
      expect(bulan.mulai, DateTime(2026, 11, 1));

      final tahun = rentangPeriode(
        PeriodeLaporan.tahunIni,
        sekarang: sekarang,
      );
      expect(tahun.mulai, DateTime(2026, 1, 1));

      final kustom = rentangPeriode(
        PeriodeLaporan.kustom,
        mulai: DateTime(2026, 11, 1),
        akhir: DateTime(2026, 11, 10, 23, 59, 59),
        sekarang: sekarang,
      );
      expect(kustom.mulai, DateTime(2026, 11, 1));
      expect(kustom.akhir.day, 10);
    });
  });

  group('laporan', () {
    test('laporan penjualan: ringkasan dan baris sesuai transaksi', () async {
      await jualRoti(jumlah: 2);
      final now = DateTime.now();
      final report = await buildReport(
        db,
        JenisLaporan.penjualan,
        DateTime(now.year, now.month, now.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
      expect(report.ringkasan.firstWhere((r) => r.label == 'Jumlah Transaksi').nilai, '1');
      expect(report.ringkasan.firstWhere((r) => r.label == 'Total Penjualan').nilai, 'Rp 10.000');
      expect(report.baris.length, 1);
      expect(report.baris.first.first, startsWith('TRX-'));
    });

    test('laporan keuntungan memakai rumus bruto - HPP - diskon - retur - pengeluaran',
        () async {
      await jualRoti(jumlah: 2, diskon: 1000);
      // Pengeluaran manual Rp 2000 (kategori Listrik).
      final kas = await db.select(db.cashAccounts).getSingle();
      await db.recordCashMovement(
        akunId: kas.id,
        tipe: 'keluar',
        kategori: 'listrik',
        jumlah: 2000,
        catatan: 'Listrik',
      );
      final now = DateTime.now();
      final report = await buildReport(
        db,
        JenisLaporan.keuntungan,
        DateTime(now.year, now.month, now.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
      String nilai(String label) =>
          report.ringkasan.firstWhere((r) => r.label == label).nilai;
      // Bruto 10000, HPP 2x3000=6000, diskon 1000, retur 0, pengeluaran 2000.
      expect(nilai('Penjualan Bruto'), 'Rp 10.000');
      expect(nilai('HPP (Harga Modal)'), 'Rp 6.000');
      expect(nilai('Diskon'), 'Rp 1.000');
      expect(nilai('Pengeluaran'), 'Rp 2.000');
      expect(nilai('Keuntungan'), 'Rp 1.000');
    });

    test('laporan stok: nilai stok dari harga modal dan jumlah menipis',
        () async {
      final now = DateTime.now();
      final report = await buildReport(
        db,
        JenisLaporan.stok,
        DateTime(now.year, now.month, now.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
      // Gula 1 kg stok 8 <= minimum 10 -> menipis.
      expect(
        report.ringkasan.firstWhere((r) => r.label == 'Stok Menipis').nilai,
        '1 produk',
      );
      expect(report.baris.length, 6); // 7 produk seed minus 1 jasa
      expect(
        report.ringkasan.firstWhere((r) => r.label == 'Jumlah Produk').nilai,
        '6',
      );
    });

    test('laporan kas: masuk, keluar, dan saldo saat ini', () async {
      await jualRoti(jumlah: 2);
      final now = DateTime.now();
      final report = await buildReport(
        db,
        JenisLaporan.kas,
        DateTime(now.year, now.month, now.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
      String nilai(String label) =>
          report.ringkasan.firstWhere((r) => r.label == label).nilai;
      expect(nilai('Uang Masuk'), 'Rp 10.000');
      expect(nilai('Saldo Kas Saat Ini'), 'Rp 10.000');
    });

    test('laporan kosong tetap punya ringkasan nol', () async {
      final report = await buildReport(
        db,
        JenisLaporan.penjualan,
        DateTime(2020, 1, 1),
        DateTime(2020, 1, 2),
      );
      expect(
        report.ringkasan.firstWhere((r) => r.label == 'Jumlah Transaksi').nilai,
        '0',
      );
      expect(report.baris, isEmpty);
    });
  });

  group('ekspor PDF dan Excel', () {
    test('PDF terbentuk, tidak kosong, diawali %PDF', () async {
      await jualRoti(jumlah: 2);
      final now = DateTime.now();
      final report = await buildReport(
        db,
        JenisLaporan.penjualan,
        DateTime(now.year, now.month, now.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
      final bytes = await buildPdfBytes(report);
      expect(bytes.isNotEmpty, isTrue);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('Excel terbentuk, tidak kosong, diawali PK (ZIP)', () async {
      await jualRoti(jumlah: 2);
      final now = DateTime.now();
      final report = await buildReport(
        db,
        JenisLaporan.keuntungan,
        DateTime(now.year, now.month, now.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
      final bytes = buildExcelBytes(report);
      expect(bytes.isNotEmpty, isTrue);
      expect(String.fromCharCodes(bytes.take(2)), 'PK');
    });

    test('nama file ekspor memakai jenis laporan dan tanggal', () {
      final report = ReportData(
        jenis: JenisLaporan.penjualan,
        mulai: DateTime(2026, 11, 20),
        akhir: DateTime(2026, 11, 20),
        ringkasan: const [],
        kolom: const [],
        baris: const [],
      );
      expect(
        namaFileEkspor(report, 'pdf', now: DateTime(2026, 11, 20)),
        'laporan-penjualan-20261120.pdf',
      );
      expect(
        namaFileEkspor(report, 'xlsx', now: DateTime(2026, 11, 20)),
        'laporan-penjualan-20261120.xlsx',
      );
    });
  });

  group('backup & restore (logika file)', () {
    test('salinBackup menyalin file dan hasilnya tidak kosong', () async {
      final temp = await Directory.systemTemp.createTemp('pos_kasir_test');
      try {
        final sumber = File('${temp.path}/pos_kasir.sqlite');
        await sumber.writeAsString('isi-database-palsu');
        final tujuan = Directory('${temp.path}/unduhan');
        final hasil = await salinBackup(
          sumber,
          tujuan,
          sekarang: DateTime(2026, 11, 20, 10, 30, 0),
        );
        expect(await hasil.exists(), isTrue);
        expect(await hasil.length(), greaterThan(0));
        expect(
          hasil.path.split('/').last,
          'pos-kasir-backup-20261120-103000.db',
        );
        expect(await hasil.readAsString(), 'isi-database-palsu');
      } finally {
        await temp.delete(recursive: true);
      }
    });

    test('salinRestore menimpa file tujuan dengan isi backup', () async {
      final temp = await Directory.systemTemp.createTemp('pos_kasir_test');
      try {
        final backup = File('${temp.path}/backup.db');
        await backup.writeAsString('data-baru');
        final tujuan = File('${temp.path}/pos_kasir.sqlite');
        await tujuan.writeAsString('data-lama');
        final hasil = await salinRestore(backup, tujuan);
        expect(await hasil.readAsString(), 'data-baru');
      } finally {
        await temp.delete(recursive: true);
      }
    });

    test('cariFileDatabaseDi menemukan file pos_kasir.sqlite', () async {
      final temp = await Directory.systemTemp.createTemp('pos_kasir_test');
      try {
        final file = File('${temp.path}/pos_kasir.sqlite');
        await file.writeAsString('x');
        expect(cariFileDatabaseDi(temp)?.path, file.path);
        expect(cariFileDatabaseDi(Directory('${temp.path}/kosong')), isNull);
      } finally {
        await temp.delete(recursive: true);
      }
    });

    test('salinBackup menolak sumber yang tidak ada', () async {
      final temp = await Directory.systemTemp.createTemp('pos_kasir_test');
      try {
        await expectLater(
          salinBackup(File('${temp.path}/tidak-ada.sqlite'), temp),
          throwsStateError,
        );
      } finally {
        await temp.delete(recursive: true);
      }
    });
  });
}
