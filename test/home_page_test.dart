import 'dart:ffi' hide Size;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/home/home_page.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

/// Halaman pengganti untuk tujuan navigasi: membuktikan HomePage
/// memanggil route yang benar tanpa bergantung pada isi halaman
/// tujuan (yang sedang dikerjakan agent lain).
class _StubPage extends StatelessWidget {
  const _StubPage({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: Center(child: Text('Halaman $label')),
    );
  }
}

/// Router khusus test: rute yang sama dengan app_router.dart, tapi
/// dibuat baru tiap test supaya lokasi tidak bocor antar test
/// (appRouter global mempertahankan lokasi terakhir).
GoRouter _routerTest() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomePage()),
      GoRoute(
        path: '/menu/stok',
        builder: (_, _) => const _StubPage(label: 'Stok'),
      ),
      GoRoute(
        path: '/produk',
        builder: (_, _) => const _StubPage(label: 'Produk'),
      ),
      GoRoute(
        path: '/transaksi',
        builder: (_, _) => const _StubPage(label: 'Transaksi'),
      ),
    ],
  );
}

Future<void> _pumpHome(WidgetTester tester, AppDatabase db) async {
  // Viewport sangat tinggi supaya seluruh ListView Beranda (termasuk
  // kartu-kartu di bawah) ikut ter-build; ListView hanya membangun
  // anak yang terlihat.
  tester.view.physicalSize = const Size(1080, 4000);
  tester.view.devicePixelRatio = 1.0;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(routerConfig: _routerTest()),
    ),
  );
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _disposeHome(WidgetTester tester) async {
  await tester.pumpWidget(Container());
  await tester.pump(const Duration(milliseconds: 100));
  tester.view.resetPhysicalSize();
  tester.view.resetDevicePixelRatio();
}

Future<int> _tambahProduk(
  AppDatabase db,
  String nama, {
  int hargaModal = 6000,
  int hargaJual = 10000,
  double stok = 100,
  double stokMinimum = 5,
}) {
  return db.insertProduct(
    ProductsCompanion.insert(
      nama: nama,
      hargaModal: Value(hargaModal),
      hargaJual: hargaJual,
      stok: Value(stok),
      stokMinimum: Value(stokMinimum),
    ),
  );
}

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  testWidgets(
    'beranda kosong: kartu Rp 0 dari data, empty state tampil, '
    'tanpa tombol Lihat Selengkapnya',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      // Sengaja tidak memanggil db.close(): menutup Drift selagi
      // StreamProvider masih berlangganan membuat test menggantung.
      // Database in-memory ikut terbuang bersama test.

      await _pumpHome(tester, db);

      expect(find.text('Penjualan Hari Ini'), findsOneWidget);
      // Kartu penjualan + Pengeluaran + Keuntungan, semua Rp 0.
      expect(find.text('Rp 0'), findsNWidgets(3));
      expect(find.text('0 transaksi'), findsOneWidget);
      expect(find.text('Belum ada penjualan'), findsOneWidget);
      expect(find.text('Stok aman'), findsOneWidget);
      expect(find.text('Belum ada transaksi hari ini'), findsOneWidget);
      expect(find.text('Lihat Selengkapnya'), findsNothing);
      expect(find.byTooltip('Stok menipis'), findsOneWidget);
      expect(find.text('Belum ada notifikasi.'), findsNothing);

      await _disposeHome(tester);
    },
  );

  testWidgets(
    'pengeluaran & keuntungan hari ini dihitung dari data asli',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final akunId = await db.insertCashAccount(nama: 'Kas');
      final kopiId = await _tambahProduk(db, 'Kopi');
      // Penjualan 2 × Rp 10.000, HPP 2 × Rp 6.000.
      await db.createSale(
        items: [
          SaleItemInput(
            productId: kopiId,
            nama: 'Kopi',
            harga: 10000,
            jumlah: 2,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 20000,
      );
      // Pengeluaran manual hari ini (masuk rumus keuntungan).
      await db.recordCashMovement(
        akunId: akunId,
        tipe: 'keluar',
        kategori: 'listrik',
        jumlah: 5000,
      );
      // Kas keluar hari ini tapi BUKAN pengeluaran manual:
      // masuk kartu Pengeluaran, tidak masuk rumus keuntungan.
      await db.recordCashMovement(
        akunId: akunId,
        tipe: 'keluar',
        kategori: 'pembelian',
        jumlah: 2000,
      );
      // Kas keluar kemarin: tidak masuk kartu hari ini.
      await db.recordCashMovement(
        akunId: akunId,
        tipe: 'keluar',
        kategori: 'listrik',
        jumlah: 9000,
        tanggal: DateTime.now().subtract(const Duration(days: 1)),
      );

      await _pumpHome(tester, db);

      // Kartu penjualan (Rp 20.000) + baris transaksi (Rp 20.000).
      expect(find.text('Rp 20.000'), findsNWidgets(2));
      expect(find.text('1 transaksi'), findsOneWidget);
      // Pengeluaran hari ini: 5.000 + 2.000.
      expect(find.text('Rp 7.000'), findsOneWidget);
      // Keuntungan: 20.000 − 12.000 − 5.000 = 3.000.
      expect(find.text('Rp 3.000'), findsOneWidget);

      await _disposeHome(tester);
    },
  );

  testWidgets('lonceng membuka halaman Stok', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await _pumpHome(tester, db);
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(find.text('Belum ada notifikasi.'), findsNothing);
    expect(find.text('Stok'), findsOneWidget);
    expect(find.text('Halaman Stok'), findsOneWidget);

    await _disposeHome(tester);
  });

  testWidgets(
    'maksimal 5 item per kartu; tombol Lihat Selengkapnya hanya di '
    'Stok Menipis & Transaksi Terakhir',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      // 6 produk stok menipis.
      for (var i = 1; i <= 6; i++) {
        await _tambahProduk(
          db,
          'Produk Menipis $i',
          stok: 1,
          stokMinimum: 5,
        );
      }
      // 6 produk terlaris (masing-masing 1 penjualan).
      for (var i = 1; i <= 6; i++) {
        final id = await _tambahProduk(db, 'Produk Laris $i');
        await db.createSale(
          items: [
            SaleItemInput(
              productId: id,
              nama: 'Produk Laris $i',
              harga: 10000,
              jumlah: 1,
            ),
          ],
          diskon: 0,
          metode: 'tunai',
          uangDiterima: 10000,
        );
      }

      await _pumpHome(tester, db);

      expect(find.text('6 transaksi'), findsOneWidget);
      // Masing-masing kartu hanya menampilkan 5 baris.
      expect(find.byIcon(Icons.warning_amber_outlined), findsNWidgets(5));
      expect(find.byIcon(Icons.shopping_bag_outlined), findsNWidgets(5));
      expect(find.textContaining('TRX-'), findsNWidgets(5));
      // Tombol hanya di Stok Menipis dan Transaksi Terakhir,
      // Produk Terlaris tanpa tombol.
      expect(find.text('Lihat Selengkapnya'), findsNWidgets(2));

      // Tombol pertama (Stok Menipis) membuka halaman Produk.
      await tester.tap(find.text('Lihat Selengkapnya').first);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Produk'), findsOneWidget);
      expect(find.text('Halaman Produk'), findsOneWidget);

      await _disposeHome(tester);
    },
  );

  testWidgets(
    'tombol Lihat Selengkapnya transaksi membuka halaman Transaksi',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final id = await _tambahProduk(db, 'Kopi');
      await db.createSale(
        items: [
          SaleItemInput(
            productId: id,
            nama: 'Kopi',
            harga: 10000,
            jumlah: 1,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 10000,
      );

      await _pumpHome(tester, db);

      // Hanya kartu Transaksi yang punya tombol (stok aman,
      // Produk Terlaris tanpa tombol).
      expect(find.text('Lihat Selengkapnya'), findsOneWidget);
      await tester.tap(find.text('Lihat Selengkapnya'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Transaksi'), findsOneWidget);
      expect(find.text('Halaman Transaksi'), findsOneWidget);

      await _disposeHome(tester);
    },
  );
}
