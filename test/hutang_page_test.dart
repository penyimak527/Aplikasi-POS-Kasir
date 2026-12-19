import 'dart:ffi' hide Size;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/hutang/hutang_page.dart';
import 'package:pos_kasir/shared/widgets/pagination_controls.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

String _tanggalHariIni() {
  final now = DateTime.now();
  final hari = now.day.toString().padLeft(2, '0');
  final bulan = now.month.toString().padLeft(2, '0');
  return '$hari/$bulan/${now.year}';
}

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  Future<(AppDatabase, ProviderContainer)> siapkanDb() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.seedIfEmpty();
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    return (db, container);
  }

  Future<void> pumpHalaman(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HutangPage()),
      ),
    );
    // Jangan pakai pumpAndSettle: stream Drift bisa terus memicu frame.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// Produk contoh dibuat sendiri: seed v5 tidak lagi membuat data contoh.
  Future<int> buatProduk(AppDatabase db) {
    return db.into(db.products).insert(
          ProductsCompanion.insert(
            nama: 'Roti Coklat',
            jenis: const Value(JenisProduk.produksi),
            hargaModal: const Value(3000),
            hargaJual: 5000,
            stok: const Value(10),
            stokMinimum: const Value(0),
          ),
        );
  }

  /// Piutang lewat penjualan kredit: total 5000, uang muka 0.
  Future<Debt> buatPiutang(AppDatabase db) async {
    final produkId = await buatProduk(db);
    final roti = await (db.select(
      db.products,
    )..where((p) => p.id.equals(produkId))).getSingle();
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
    return (await db.select(db.debts).get()).first;
  }

  /// Buka dialog bayar (sebagian atau lunasi) dari kartu pertama.
  /// Panggil [bukaTabPiutang] dulu bila kartunya piutang.
  Future<void> bukaTabPiutang(WidgetTester tester) async {
    await tester.tap(find.text('Piutang Pelanggan'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> bukaDialog(
    WidgetTester tester, {
    required bool lunasi,
  }) async {
    await tester.tap(find.text(lunasi ? 'Lunasi' : 'Terima Sebagian'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(Dialog), findsOneWidget);
  }

  Finder kolomJumlah() =>
      find.widgetWithText(TextFormField, 'Jumlah (Rp) *');

  Future<void> isiJumlah(WidgetTester tester, String teks) async {
    await tester.enterText(kolomJumlah(), teks);
    await tester.pump();
  }

  testWidgets('tab bernama "Hutang Pembelian" dan "Piutang Pelanggan"',
      (tester) async {
    final (_, container) = await siapkanDb();

    await pumpHalaman(tester, container);

    expect(find.text('Hutang & Piutang'), findsOneWidget);
    expect(find.text('Hutang Pembelian'), findsOneWidget);
    expect(find.text('Piutang Pelanggan'), findsOneWidget);
    expect(find.text('Hutang'), findsNothing);
    expect(find.text('Piutang'), findsNothing);

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('dialog bayar lebih lebar (maxWidth 560) di layar lebar',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final (db, container) = await siapkanDb();
    await buatPiutang(db);

    await pumpHalaman(tester, container);
    await bukaTabPiutang(tester);
    await bukaDialog(tester, lunasi: false);

    // Dialog sendiri mengisi layar; permukaan Material di dalamnya
    // yang selebar konten (dibatasi maxWidth 560).
    final permukaan = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(Material),
    );
    expect(tester.getSize(permukaan.first).width, 560);

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('kembalian muncul saat nominal lebih besar dari sisa',
      (tester) async {
    final (db, container) = await siapkanDb();
    await buatPiutang(db);

    await pumpHalaman(tester, container);
    await bukaTabPiutang(tester);
    await bukaDialog(tester, lunasi: false);

    expect(find.textContaining('Kembalian'), findsNothing);
    await isiJumlah(tester, '6000');
    expect(find.text('Kembalian: Rp 1.000'), findsOneWidget);

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets(
      'kembalian tidak muncul saat nominal sama atau kurang dari sisa',
      (tester) async {
    final (db, container) = await siapkanDb();
    await buatPiutang(db);

    await pumpHalaman(tester, container);
    await bukaTabPiutang(tester);
    await bukaDialog(tester, lunasi: false);

    await isiJumlah(tester, '4000');
    expect(find.textContaining('Kembalian'), findsNothing);
    await isiJumlah(tester, '5000');
    expect(find.textContaining('Kembalian'), findsNothing);

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('urutan field dialog: Jumlah, Kembalian, Metode, Akun, '
      'Tanggal, Catatan', (tester) async {
    final (db, container) = await siapkanDb();
    await buatPiutang(db);

    await pumpHalaman(tester, container);
    await bukaTabPiutang(tester);
    await bukaDialog(tester, lunasi: false);
    await isiJumlah(tester, '6000');

    // Urutan tampil dari atas ke bawah di layar.
    final urutan = [
      'Jumlah (Rp) *',
      'Kembalian: Rp 1.000',
      'Metode *',
      'Akun Kas/Bank *',
      'Tanggal',
      'Catatan',
    ];
    var ySebelumnya = -1.0;
    for (final label in urutan) {
      final posisi = tester.getTopLeft(find.text(label));
      expect(
        posisi.dy,
        greaterThan(ySebelumnya),
        reason: '$label harus tampil setelah field sebelumnya',
      );
      ySebelumnya = posisi.dy;
    }

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('jumlah Lunasi terisi otomatis dan terformat (5.000)',
      (tester) async {
    final (db, container) = await siapkanDb();
    await buatPiutang(db);

    await pumpHalaman(tester, container);
    await bukaTabPiutang(tester);
    await bukaDialog(tester, lunasi: true);

    final kolom = tester.widget<EditableText>(
      find.descendant(
        of: kolomJumlah(),
        matching: find.byType(EditableText),
      ),
    );
    expect(kolom.controller.text, '5.000');

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('tanggal default hari ini dan bisa diubah lewat date picker',
      (tester) async {
    final (db, container) = await siapkanDb();
    await buatPiutang(db);

    await pumpHalaman(tester, container);
    await bukaTabPiutang(tester);
    await bukaDialog(tester, lunasi: false);

    final hariIni = _tanggalHariIni();
    expect(find.text(hariIni), findsOneWidget);

    // Buka date picker lewat field tanggal.
    await tester.tap(find.text(hariIni));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(DatePickerDialog), findsOneWidget);

    // Pilih hari lain di bulan yang sama.
    final now = DateTime.now();
    final hariPilih = now.day == 20 ? 21 : 20;
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('$hariPilih'),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('OK'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    final tanggalBaru =
        '${hariPilih.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year}';
    expect(find.text(tanggalBaru), findsOneWidget);
    expect(find.byType(DatePickerDialog), findsNothing);

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('nominal lebih besar dari sisa bisa disimpan; '
      'hutang/piutang menjadi lunas', (tester) async {
    final (db, container) = await siapkanDb();
    final piutang = await buatPiutang(db);
    expect(piutang.sisa, 5000);

    await pumpHalaman(tester, container);
    await bukaTabPiutang(tester);
    await bukaDialog(tester, lunasi: false);

    await isiJumlah(tester, '6000');
    expect(find.text('Kembalian: Rp 1.000'), findsOneWidget);
    await tester.tap(find.text('Simpan'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    // Dialog tertutup tanda simpan berhasil.
    expect(find.byType(Dialog), findsNothing);
    final setelah = (await db.select(db.debts).get()).first;
    expect(setelah.sisa, 0);
    expect(setelah.status, 'lunas');
    // Yang dicatat sebagai pembayaran adalah sebesar sisa (clamp),
    // bukan nominal penuh; kembalian tidak disimpan.
    final pembayaran = await db.getDebtPayments(piutang.id);
    expect(pembayaran.length, 1);
    expect(pembayaran.first.jumlah, 5000);

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('pembayaran dengan tanggal yang dipilih tersimpan',
      (tester) async {
    final (db, container) = await siapkanDb();
    final piutang = await buatPiutang(db);

    await pumpHalaman(tester, container);
    await bukaTabPiutang(tester);
    await bukaDialog(tester, lunasi: false);

    // Ubah tanggal ke hari lain di bulan yang sama.
    final now = DateTime.now();
    final hariPilih = now.day == 20 ? 21 : 20;
    await tester.tap(find.text(_tanggalHariIni()));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('$hariPilih'),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('OK'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    await isiJumlah(tester, '2000');
    await tester.tap(find.text('Simpan'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    final pembayaran = await db.getDebtPayments(piutang.id);
    expect(pembayaran.length, 1);
    expect(pembayaran.first.jumlah, 2000);
    expect(pembayaran.first.tanggal.day, hariPilih);
    expect(pembayaran.first.tanggal.month, now.month);
    expect(pembayaran.first.tanggal.year, now.year);

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('paginasi daftar hutang: 10 per halaman, pindah halaman',
      (tester) async {
    final (db, container) = await siapkanDb();
    for (var i = 1; i <= 12; i++) {
      final supplierId = await db.insertSupplier(
        nama: 'Supplier ${i.toString().padLeft(2, '0')}',
      );
      await db.into(db.debts).insert(
            DebtsCompanion.insert(
              tipe: 'hutang',
              kontakId: Value(supplierId),
              total: 10000,
              sisa: 10000,
            ),
          );
    }

    await pumpHalaman(tester, container);

    // Halaman 1 (terbaru dulu): Supplier 12..03; 02 dan 01 belum tampil.
    expect(find.text('Supplier 12'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Supplier 03'),
      300,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Supplier 03'), findsOneWidget);
    expect(find.text('Supplier 02'), findsNothing);
    expect(find.text('Supplier 01'), findsNothing);
    final kontrol = tester.widget<PaginationControls>(
      find.byType(PaginationControls),
    );
    expect(kontrol.currentPage, 1);
    expect(kontrol.totalPages, 2);
    expect(kontrol.perPage, 10);

    // Pindah ke halaman 2: hanya Supplier 02 dan 01.
    kontrol.onPageChanged(2);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Supplier 02'), findsOneWidget);
    expect(find.text('Supplier 01'), findsOneWidget);
    expect(find.text('Supplier 12'), findsNothing);
    expect(
      tester
          .widget<PaginationControls>(find.byType(PaginationControls))
          .currentPage,
      2,
    );

    // Ubah per halaman jadi 20: semua 12 tampil, kontrol hilang.
    tester
        .widget<PaginationControls>(find.byType(PaginationControls))
        .onPerPageChanged(20);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // Daftar sempat di-scroll ke bawah; scroll kembali ke atas dulu.
    await tester.scrollUntilVisible(
      find.text('Supplier 12'),
      -300,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Supplier 12'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Supplier 01'),
      300,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Supplier 01'), findsOneWidget);
    expect(find.byType(PaginationControls), findsNothing);

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('tanpa hutang berlebih kontrol paginasi tidak tampil',
      (tester) async {
    final (db, container) = await siapkanDb();
    await buatPiutang(db);

    await pumpHalaman(tester, container);
    await tester.tap(find.text('Piutang Pelanggan'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(find.text('Lunasi'), findsOneWidget);
    expect(find.byType(PaginationControls), findsNothing);

    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
