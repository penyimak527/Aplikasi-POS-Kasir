import 'dart:ffi' hide Size;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/produksi/production_form_page.dart';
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

  /// Pompa form dengan viewport tinggi supaya seluruh form muat
  /// tanpa scroll.
  Future<void> pumpForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: ProductionFormPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
  }

  Future<void> disposeForm(WidgetTester tester) async {
    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Urutan vertikal (atas ke bawah) dari label-label form.
  List<double> posisiLabel(WidgetTester tester, List<String> label) {
    return [
      for (final teks in label)
        tester.getTopLeft(find.text(teks)).dy,
    ];
  }

  testWidgets('urutan field: Produk, Jumlah, Total Biaya, Tanggal, Exp',
      (tester) async {
    await pumpForm(tester);
    final posisi = posisiLabel(tester, [
      'Produk *',
      'Jumlah Hasil Produksi *',
      'Total Biaya (Rp)',
      'Tanggal Produksi',
      'Tanggal Kedaluwarsa (opsional)',
    ]);
    for (var i = 0; i < posisi.length - 1; i++) {
      expect(posisi[i], lessThan(posisi[i + 1]));
    }
    expect(
      find.text('Tidak ada tanggal kedaluwarsa'),
      findsOneWidget,
    );
    await disposeForm(tester);
  });

  testWidgets('field exp tersimpan ke riwayat produksi', (tester) async {
    await pumpForm(tester);
    // Pilih produk buatan sendiri.
    await tester.tap(find.text('Roti Coklat'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Jumlah Hasil Produksi *'),
      '10',
    );
    // Pilih tanggal kedaluwarsa lewat date picker (OK = tanggal awal).
    await tester.tap(find.text('Pilih'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('OK'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Tidak ada tanggal kedaluwarsa'), findsNothing);

    await tester.tap(find.text('Simpan Produksi'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    final productions = await db.select(db.productions).get();
    expect(productions.length, 1);
    expect(productions.first.kedaluwarsa, isNotNull);
    final roti = (await db.select(db.products).get())
        .firstWhere((p) => p.nama == 'Roti Coklat');
    expect(roti.stok, 55); // 45 + 10
    await disposeForm(tester);
  });

  testWidgets('tanpa exp, kedaluwarsa tersimpan null', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.text('Roti Keju'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Jumlah Hasil Produksi *'),
      '5',
    );
    await tester.tap(find.text('Simpan Produksi'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    final productions = await db.select(db.productions).get();
    expect(productions.length, 1);
    expect(productions.first.kedaluwarsa, isNull);
    await disposeForm(tester);
  });
}
