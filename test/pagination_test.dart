import 'dart:ffi' hide Size;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';

import 'seed_contoh.dart';

import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/produk/produk_page.dart';
import 'package:pos_kasir/features/produksi/produksi_page.dart';
import 'package:pos_kasir/features/stok/stok_page.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

void main() {
  group('Paginasi halaman daftar (database in-memory)', () {
    setUpAll(() {
      open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
    });

    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await seedContoh(db);
      // Seed berisi 7 produk; tambah 12 lagi jadi 19 total.
      // Urutan tampil berdasarkan nama: Aqua, Gula, Indomie, Jasa,
      // Produk Uji 01..12, Roti Coklat, Roti Keju, Teh Botol.
      for (var i = 1; i <= 12; i++) {
        await db.insertProduct(
          ProductsCompanion.insert(
            nama: 'Produk Uji ${i.toString().padLeft(2, '0')}',
            hargaJual: 1000 + i,
          ),
        );
      }
    });

    Future<void> pumpProdukPage(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(home: ProdukPage()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
    }

    testWidgets('halaman 1 tampil 10 pertama, halaman 2 tampil sisanya', (
      tester,
    ) async {
      await pumpProdukPage(tester);
      // Halaman 1: 10 pertama (sampai Produk Uji 06).
      expect(find.text('Produk Uji 06'), findsOneWidget);
      expect(find.text('Produk Uji 07'), findsNothing);
      expect(find.text('Roti Coklat'), findsNothing);
      // Pindah ke halaman 2.
      await tester.tap(find.text('2'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Produk Uji 07'), findsOneWidget);
      expect(find.text('Roti Coklat'), findsOneWidget);
      expect(find.text('Produk Uji 06'), findsNothing);
      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('ganti per halaman ke 20 menampilkan semua 19 produk', (
      tester,
    ) async {
      await pumpProdukPage(tester);
      expect(find.text('Roti Coklat'), findsNothing);
      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('20').last);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Roti Coklat'), findsOneWidget);
      expect(find.text('Produk Uji 01'), findsOneWidget);
      // Hanya 1 halaman, tombol halaman 2 hilang.
      expect(find.text('2'), findsNothing);
      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('pencarian mereset ke halaman 1', (tester) async {
      await pumpProdukPage(tester);
      // Pindah dulu ke halaman 2.
      await tester.tap(find.text('2'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Roti Coklat'), findsOneWidget);
      // Cari 'Roti': hasil 2 produk, harus kembali ke halaman 1.
      await tester.enterText(find.byType(TextField), 'Roti');
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Roti Coklat'), findsOneWidget);
      expect(find.text('Roti Keju'), findsOneWidget);
      expect(find.text('2'), findsNothing);
      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('tombol Stok Opname tampil, label Sesuaikan hilang', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(home: StokPage()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Stok Opname'), findsOneWidget);
      expect(find.text('Sesuaikan'), findsNothing);
      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('produksi tanpa kedaluwarsa tidak menampilkan Exp', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(home: ProduksiPage()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      // Belum ada produksi: empty state, dan tidak crash.
      expect(find.text('Belum ada produksi'), findsOneWidget);
      expect(find.textContaining('Exp:'), findsNothing);
      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    });
  });
}
