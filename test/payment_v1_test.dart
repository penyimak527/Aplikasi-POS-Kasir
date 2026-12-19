import 'dart:ffi';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';

import 'seed_contoh.dart';
import 'package:pos_kasir/features/kasir/payment_config.dart';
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
    return (await (db.select(
      db.products,
    )..where((p) => p.nama.equals(nama))).getSingle());
  }

  Future<int> jualTransfer({
    required Product produk,
    required int uangDiterima,
  }) async {
    return db.createSale(
      items: [
        SaleItemInput(
          productId: produk.id,
          nama: produk.nama,
          harga: produk.hargaJual,
          jumlah: 1,
        ),
      ],
      diskon: 0,
      metode: 'transfer',
      uangDiterima: uangDiterima,
    );
  }

  group('pengaturan metode bayar', () {
    test('semua metode aktif secara default', () async {
      final pengaturan = <String, String>{};
      expect(isMetodeAktif('tunai', pengaturan), isTrue);
      expect(isMetodeAktif('transfer', pengaturan), isTrue);
      expect(isMetodeAktif('qris', pengaturan), isTrue);
      expect(isMetodeAktif('kredit', pengaturan), isTrue);
    });

    test('metode yang dimatikan tidak aktif; tunai tidak bisa dimatikan',
        () async {
      await db.upsertSetting(kunciBayarQris, 'false');
      await db.upsertSetting(kunciBayarTransfer, 'false');
      final pengaturan = {
        kunciBayarQris: await db.getSetting(kunciBayarQris) ?? '',
        kunciBayarTransfer: await db.getSetting(kunciBayarTransfer) ?? '',
      };
      expect(isMetodeAktif('qris', pengaturan), isFalse);
      expect(isMetodeAktif('transfer', pengaturan), isFalse);
      expect(isMetodeAktif('tunai', pengaturan), isTrue);
      expect(isMetodeAktif('kredit', pengaturan), isTrue);
    });

    test('path gambar QRIS bisa disimpan dan dihapus', () async {
      expect(await db.getSetting(kunciQrisGambar), null);
      await db.upsertSetting(kunciQrisGambar, '/dokumen/qris.jpg');
      expect(await db.getSetting(kunciQrisGambar), '/dokumen/qris.jpg');
      await db.deleteSetting(kunciQrisGambar);
      expect(await db.getSetting(kunciQrisGambar), null);
    });
  });

  group('rekening transfer', () {
    test('tambah, daftar aktif, nonaktifkan, hapus', () async {
      final id = await db.insertRekening(
        RekeningCompanion.insert(
          bank: 'BCA',
          nomor: '1234567890',
          atasNama: const Value('Toko Serba Ada'),
        ),
      );
      await db.insertRekening(
        RekeningCompanion.insert(bank: 'DANA', nomor: '081234567890'),
      );
      var aktif = await db.getRekeningAktif();
      expect(aktif.length, 2);

      await db.updateRekening(
        id,
        const RekeningCompanion(aktif: Value(false)),
      );
      aktif = await db.getRekeningAktif();
      expect(aktif.length, 1);
      expect(aktif.first.bank, 'DANA');

      await db.deleteRekening(id);
      final semua = await db.select(db.rekening).get();
      expect(semua.length, 1);
    });
  });

  group('nominal diterima di transfer/QRIS/kredit', () {
    test('transfer menyimpan uangDiterima ke penjualan', () async {
      final roti = await produkByNama('Roti Coklat');
      final saleId = await jualTransfer(
        produk: roti,
        uangDiterima: 5000,
      );
      final sale = await (db.select(
        db.sales,
      )..where((s) => s.id.equals(saleId))).getSingle();
      expect(sale.metode, 'transfer');
      expect(sale.uangDiterima, 5000);
      expect(sale.total, 5000);
    });

    test('transfer dengan uang diterima kurang dari total ditolak',
        () async {
      final roti = await produkByNama('Roti Coklat');
      await expectLater(
        () => jualTransfer(produk: roti, uangDiterima: 4000),
        throwsStateError,
      );
    });

    test('QRIS tanpa uang diterima ditolak', () async {
      final roti = await produkByNama('Roti Coklat');
      await expectLater(
        () => db.createSale(
          items: [
            SaleItemInput(
              productId: roti.id,
              nama: roti.nama,
              harga: roti.hargaJual,
              jumlah: 1,
            ),
          ],
          diskon: 0,
          metode: 'qris',
        ),
        throwsStateError,
      );
    });

    test('kredit dengan uang muka mengurangi sisa piutang', () async {
      final roti = await produkByNama('Roti Coklat');
      final saleId = await db.createSale(
        items: [
          SaleItemInput(
            productId: roti.id,
            nama: roti.nama,
            harga: roti.hargaJual,
            jumlah: 1,
          ),
        ],
        diskon: 0,
        metode: 'kredit',
        uangDiterima: 2000,
        pelangganNama: 'Budi',
      );
      final sale = await (db.select(
        db.sales,
      )..where((s) => s.id.equals(saleId))).getSingle();
      expect(sale.uangDiterima, 2000);
      final debts = await db.select(db.debts).get();
      expect(debts.length, 1);
      expect(debts.first.total, 5000);
      expect(debts.first.sudahDibayar, 2000);
      expect(debts.first.sisa, 3000);
      expect(debts.first.status, 'belum_lunas');
    });

    test('kredit tanpa uang muka: sisa tetap penuh seperti dulu', () async {
      final roti = await produkByNama('Roti Coklat');
      await db.createSale(
        items: [
          SaleItemInput(
            productId: roti.id,
            nama: roti.nama,
            harga: roti.hargaJual,
            jumlah: 1,
          ),
        ],
        diskon: 0,
        metode: 'kredit',
        pelangganNama: 'Budi',
      );
      final debts = await db.select(db.debts).get();
      expect(debts.first.sudahDibayar, 0);
      expect(debts.first.sisa, 5000);
    });

    test('kredit uang muka penuh melunasi piutang', () async {
      final roti = await produkByNama('Roti Coklat');
      await db.createSale(
        items: [
          SaleItemInput(
            productId: roti.id,
            nama: roti.nama,
            harga: roti.hargaJual,
            jumlah: 1,
          ),
        ],
        diskon: 0,
        metode: 'kredit',
        uangDiterima: 5000,
        pelangganNama: 'Budi',
      );
      final debts = await db.select(db.debts).get();
      expect(debts.first.sisa, 0);
      expect(debts.first.status, 'lunas');
    });
  });
}
