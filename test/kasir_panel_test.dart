import 'dart:ffi' hide Size;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/core/theme/app_theme.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/kasir/kasir_page.dart';
import 'package:sqlite3/src/ffi/load_library.dart';


/// Produk uji pengganti data seed (seedIfEmpty kini tidak lagi
/// mengisi produk contoh).
Future<Product> _tambahProduk(
  AppDatabase db, {
  required String nama,
  required int hargaJual,
  required double stok,
}) async {
  final kategoriId = await db
      .into(db.categories)
      .insert(CategoriesCompanion.insert(nama: 'Umum'));
  final id = await db.into(db.products).insert(
    ProductsCompanion.insert(
      nama: nama,
      kategoriId: Value(kategoriId),
      jenis: const Value(JenisProduk.dagangan),
      satuan: const Value('Pcs'),
      hargaModal: const Value(0),
      hargaJual: hargaJual,
      stok: Value(stok),
      stokMinimum: const Value(0),
    ),
  );
  return (await db.select(db.products).get()).firstWhere((p) => p.id == id);
}

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  testWidgets(
    'panel keranjang di layar HP (375px): teks ringkasan tetap horizontal',
    (tester) async {
      // Ukuran layar HP seperti di screenshot Bos (750x1536 @2x).
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await _tambahProduk(db, nama: 'Aqua 600 ml', hargaJual: 4000, stok: 120);
      // Sengaja tidak memanggil db.close(): menutup Drift selagi
      // StreamProvider masih berlangganan membuat test menggantung.
      // Database in-memory ikut terbuang bersama test.

      // Pakai tema asli aplikasi (AppTheme.dark): bug panel vertikal
      // dulu hanya muncul dengan tema ini, karena minimumSize tombol
      // di tema pernah tak terbatas.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const KasirPage(),
          ),
        ),
      );
      // Jangan pakai pumpAndSettle: stream Drift bisa terus memicu frame.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      expect(find.text('Aqua 600 ml'), findsOneWidget);

      final summaryFinder = find.textContaining('Keranjang (0)');
      expect(summaryFinder, findsOneWidget);
      final summarySize = tester.getSize(summaryFinder);
      // ignore: avoid_print
      print('ukuran teks ringkasan (HP 375px): $summarySize');
      expect(
        summarySize.width,
        greaterThan(100),
        reason: 'Teks ringkasan terlalu sempit: $summarySize',
      );
      expect(
        summarySize.height,
        lessThan(80),
        reason: 'Teks ringkasan terlalu tinggi (vertikal): $summarySize',
      );

      expect(find.text('Bayar'), findsOneWidget);

      // Dispose scope selagi test masih berjalan: saat StreamProvider
      // di-dispose, Drift menjadwalkan Timer(0) untuk menutup stream;
      // pump berikut menjalankannya, supaya postTest tidak gagal
      // karena "Timer is still pending".
      await tester.pumpWidget(Container());
      // Maju sedikit supaya Timer(0) Drift ikut jalan.
      await tester.pump(const Duration(milliseconds: 100));
    },
  );

  testWidgets(
    'input angka keranjang: ketik jumlah langsung, batas stok ditegakkan',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      // Stok Roti Coklat = 45.
      final roti = await _tambahProduk(
        db,
        nama: 'Roti Coklat',
        hargaJual: 5000,
        stok: 45,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const KasirPage(),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      // Tambah 1 Roti Coklat dari grid.
      await tester.tap(find.text('Roti Coklat'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      final qtyField = find.byKey(
        ValueKey('jumlah_keranjang_${roti.id}'),
      );
      expect(qtyField, findsOneWidget);
      expect(find.text('Rp 5.000 x 1'), findsOneWidget);

      // Ketik 100 langsung: melebihi stok 45, diklem ke 45.
      await tester.enterText(qtyField, '100');
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Rp 5.000 x 45'), findsOneWidget);

      // Ketik 3: jumlah berubah jadi 3.
      await tester.enterText(qtyField, '3');
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Rp 5.000 x 3'), findsOneWidget);

      // Tombol hapus item tetap ada dan berfungsi.
      await tester.tap(find.byTooltip('Hapus'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Rp 5.000 x 3'), findsNothing);
      expect(find.text('Keranjang (0)'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );

  testWidgets(
    'kasir kosong: tampil empty state Belum ada produk',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Sengaja tanpa seedIfEmpty: instalasi baru yang data contohnya
      // sudah dihapus.
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const KasirPage(),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      expect(find.text('Belum ada produk'), findsOneWidget);
      expect(find.text('Produk tidak ditemukan.'), findsNothing);
      // Panel keranjang dan tombol Bayar (nonaktif) tetap tampil.
      expect(find.text('Keranjang (0)'), findsOneWidget);
      expect(find.text('Bayar'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );
}
