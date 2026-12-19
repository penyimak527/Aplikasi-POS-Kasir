import 'dart:ffi' hide Size;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/produk/product_form_page.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

import 'seed_contoh.dart';

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedContoh(db);
  });

  // Sengaja tidak memanggil db.close(): menutup Drift selagi
  // StreamProvider masih berlangganan membuat test menggantung.
  // Database in-memory ikut terbuang bersama test.

  Future<Product> produkByNama(String nama) async {
    final products = await db.select(db.products).get();
    return products.firstWhere((p) => p.nama == nama);
  }

  /// Pompa form dengan viewport tinggi supaya seluruh form muat
  /// tanpa scroll (ListView membangun item secara lazy; tanpa ini
  /// tombol Simpan dan error di field atas tidak ada di tree).
  /// [overrideKategori] false memakai kategori asli dari database
  /// (dibutuhkan saat edit produk yang kategorinya bukan id 1).
  Future<void> pumpForm(
    WidgetTester tester, {
    AppDatabase? database,
    Product? product,
    bool overrideKategori = true,
  }) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database ?? db),
          if (overrideKategori)
            categoriesProvider.overrideWith(
              (ref) => Stream.value(const [Category(id: 1, nama: 'Roti')]),
            ),
        ],
        child: MaterialApp(home: ProductFormPage(product: product)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
  }

  Future<void> disposeForm(WidgetTester tester) async {
    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> tapSimpan(WidgetTester tester) async {
    await tester.tap(find.text('Simpan Produk'));
    await tester.pump();
  }

  testWidgets('form kosong menampilkan error field wajib saat disimpan',
      (tester) async {
    await pumpForm(tester);
    await tapSimpan(tester);
    expect(find.text('Nama produk wajib diisi.'), findsOneWidget);
    expect(
      find.text('Harga jual wajib diisi dan lebih dari 0.'),
      findsOneWidget,
    );
    await disposeForm(tester);
  });

  testWidgets('memilih jenis Jasa menyembunyikan field stok',
      (tester) async {
    await pumpForm(tester);
    // Dropdown pertama adalah Jenis Produk.
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Jasa').last);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.textContaining('Jasa tidak memakai stok'), findsOneWidget);
    expect(find.text('Stok'), findsNothing);
    await disposeForm(tester);
  });

  testWidgets('isi valid menyimpan produk baru ke database', (tester) async {
    await pumpForm(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Produk *'),
      'Kerupuk',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Harga Jual (Rp) *'),
      '2000',
    );
    await tapSimpan(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    final products = await db.select(db.products).get();
    expect(products.map((p) => p.nama), contains('Kerupuk'));
    await disposeForm(tester);
  });

  testWidgets('stok tampil readonly dan simpan tidak mengubah stok',
      (tester) async {
    final roti = await produkByNama('Roti Coklat');
    await pumpForm(tester, product: roti, overrideKategori: false);
    // Stok hanya tampil sebagai teks, bukan field yang bisa diedit.
    expect(find.text('Stok saat ini'), findsOneWidget);
    expect(find.textContaining('45 Pcs'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Stok'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Produk *'),
      'Roti Coklat Baru',
    );
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    final sesudah = await produkByNama('Roti Coklat Baru');
    expect(sesudah.stok, 45);
    await disposeForm(tester);
  });

  testWidgets('produk baru mulai dari stok 0', (tester) async {
    await pumpForm(tester);
    expect(find.textContaining('0 (produk baru mulai dari stok 0)'),
        findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Produk *'),
      'Keripik',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Harga Jual (Rp) *'),
      '3000',
    );
    await tapSimpan(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    final keripik = await produkByNama('Keripik');
    expect(keripik.stok, 0);
    await disposeForm(tester);
  });

  testWidgets('hapus produk stok > 0 ditolak, jasa berhasil dihapus',
      (tester) async {
    // Barang dengan stok 45: hapus ditolak.
    final roti = await produkByNama('Roti Coklat');
    await pumpForm(tester, product: roti, overrideKategori: false);
    expect(find.text('Hapus Produk'), findsOneWidget);
    await tester.tap(find.text('Hapus Produk'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Hapus produk?'), findsOneWidget);
    expect(find.textContaining('Riwayat transaksi'), findsOneWidget);
    await tester.tap(find.text('Hapus'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Stok produk masih ada'), findsOneWidget);
    expect((await db.select(db.products).get()).map((p) => p.nama),
        contains('Roti Coklat'));
    await disposeForm(tester);

    // Jasa (tanpa stok): hapus berhasil.
    final jasa = await produkByNama('Jasa Fotokopi');
    await pumpForm(tester, product: jasa, overrideKategori: false);
    await tester.tap(find.text('Hapus Produk'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Hapus'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect((await db.select(db.products).get()).map((p) => p.nama),
        isNot(contains('Jasa Fotokopi')));
    await disposeForm(tester);
  });

  testWidgets('kategori kosong tidak crash dan bisa tambah kategori',
      (tester) async {
    // Database tanpa kategori sama sekali (instalasi baru).
    final dbKosong = AppDatabase.forTesting(NativeDatabase.memory());
    await dbKosong.seedIfEmpty();
    await pumpForm(tester, database: dbKosong, overrideKategori: false);
    expect(find.textContaining('Belum ada kategori'), findsOneWidget);

    await tester.tap(find.text('Tambah Kategori'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Kategori *'),
      'Camilan',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    final kategori = await dbKosong.select(dbKosong.categories).get();
    expect(kategori.map((k) => k.nama), contains('Camilan'));
    expect(find.text('Camilan'), findsOneWidget);
    await disposeForm(tester);
  });
}
