import 'dart:ffi' hide Size;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/pembelian/purchase_form_page.dart';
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

  Future<void> pumpForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: PurchaseFormPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
  }

  Future<void> disposeForm(WidgetTester tester) async {
    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('pemilih produk menampilkan 5 + cari memfilter', (
    tester,
  ) async {
    await pumpForm(tester);
    // 6 produk non-jasa di seed, diurutkan alfabetis; hanya 5
    // pertama yang tampil.
    for (final nama in [
      'Aqua 600 ml',
      'Gula 1 kg',
      'Indomie Goreng',
      'Roti Coklat',
      'Roti Keju',
    ]) {
      expect(find.text(nama), findsOneWidget);
    }
    expect(find.text('Teh Botol'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Cari produk'),
      'Teh',
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Teh Botol'), findsOneWidget);
    expect(find.text('Aqua 600 ml'), findsNothing);
    await disposeForm(tester);
  });

  testWidgets('harga beli terisi otomatis dengan format ribuan', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.tap(find.text('Aqua 600 ml'));
    await tester.pump(const Duration(milliseconds: 200));

    final hargaField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Harga Beli (Rp) *'),
    );
    // Harga modal Aqua 600 ml = 3000 -> tampil "3.000", bukan "3000".
    expect(hargaField.controller!.text, '3.000');
    await disposeForm(tester);
  });

  testWidgets('harga beli yang sudah diisi tidak ditimpa otomatis', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Harga Beli (Rp) *'),
      '9999',
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Aqua 600 ml'));
    await tester.pump(const Duration(milliseconds: 200));

    final hargaField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Harga Beli (Rp) *'),
    );
    expect(hargaField.controller!.text, '9.999');
    await disposeForm(tester);
  });

  testWidgets('simpan pembelian menambah stok', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.text('Aqua 600 ml'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Jumlah *'),
      '10',
    );
    await tester.tap(find.text('Simpan Pembelian'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    final aqua = (await db.select(db.products).get())
        .firstWhere((p) => p.nama == 'Aqua 600 ml');
    expect(aqua.stok, 130); // 120 + 10
    await disposeForm(tester);
  });
}
