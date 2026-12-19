import 'dart:ffi' hide Size;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/stok/stock_adjust_page.dart';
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

  Future<void> pumpPage(WidgetTester tester, String jenis) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: StockAdjustPage(jenis: jenis)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
  }

  Future<void> disposePage(WidgetTester tester) async {
    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('judul penyesuaian diganti menjadi Stok Opname', (
    tester,
  ) async {
    await pumpPage(tester, 'penyesuaian');
    expect(find.text('Stok Opname'), findsOneWidget);
    expect(find.text('Penyesuaian Stok'), findsNothing);
    expect(find.text('Penyesuaian'), findsNothing);
    expect(find.text('Stok Baru *'), findsOneWidget);
    await disposePage(tester);
  });

  testWidgets('pemilih produk menampilkan 5 + cari memfilter', (
    tester,
  ) async {
    await pumpPage(tester, 'penyesuaian');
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

    await tester.tap(find.text('Teh Botol'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Dipilih: Teh Botol'), findsOneWidget);
    expect(find.textContaining('Stok saat ini: 48 Pcs'), findsOneWidget);
    await disposePage(tester);
  });

  testWidgets('stok opname menyimpan stok baru', (tester) async {
    await pumpPage(tester, 'penyesuaian');
    await tester.tap(find.text('Gula 1 kg'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Stok Baru *'),
      '20',
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Stok Baru *'),
      '20',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    final gula = (await db.select(db.products).get())
        .firstWhere((p) => p.nama == 'Gula 1 kg');
    expect(gula.stok, 20);
    await disposePage(tester);
  });
}
