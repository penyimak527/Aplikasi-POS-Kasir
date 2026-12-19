import 'dart:ffi' hide Size;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/pembelian/purchase_return_page.dart';
import 'package:pos_kasir/features/retur/sale_return_form_page.dart';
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

  Future<int> aquaId() async {
    final products = await db.select(db.products).get();
    return products.firstWhere((p) => p.nama == 'Aqua 600 ml').id;
  }

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: page),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> disposePage(WidgetTester tester) async {
    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Halaman retur membuat Future baru di tiap build (pola asli
  /// halaman ini), jadi setelah setState perlu beberapa frame sampai
  /// FutureBuilder kembali menampilkan data segar.
  Future<void> pumpSettle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Finder jumlahReturField() =>
      find.widgetWithText(TextField, 'Jumlah retur');

  group('retur pembelian', () {
    late int purchaseId;

    setUp(() async {
      purchaseId = await db.createPurchase(
        items: [
          PurchaseItemInput(
            productId: await aquaId(),
            jumlah: 10,
            hargaBeli: 3000,
          ),
        ],
        metode: 'tunai',
      );
    });

    testWidgets('melebihi batas dijepit ke maksimal + pesan', (
      tester,
    ) async {
      await pumpPage(tester, PurchaseReturnPage(purchaseId: purchaseId));
      expect(jumlahReturField(), findsOneWidget);

      await tester.enterText(jumlahReturField(), '150');
      await pumpSettle(tester);
      expect(find.text('Maksimal 10'), findsOneWidget);
      // Total dihitung dari jumlah yang dijepit: 10 x 3000.
      expect(find.text('Rp 30.000'), findsOneWidget);
      final field = tester.widget<TextField>(jumlahReturField());
      expect(field.controller!.text, '10');
      await disposePage(tester);
    });

    testWidgets('jumlah valid mengubah total retur', (tester) async {
      await pumpPage(tester, PurchaseReturnPage(purchaseId: purchaseId));
      await tester.enterText(jumlahReturField(), '4');
      await pumpSettle(tester);
      expect(find.text('Maksimal 10'), findsNothing);
      expect(find.text('Rp 12.000'), findsOneWidget);
      await disposePage(tester);
    });

    testWidgets('simpan retur mengurangi stok dan sisa', (tester) async {
      await pumpPage(tester, PurchaseReturnPage(purchaseId: purchaseId));
      await tester.enterText(jumlahReturField(), '3');
      await pumpSettle(tester);
      await tester.tap(find.text('Simpan Retur'));
      await pumpSettle(tester);
      final aqua = (await db.select(db.products).get())
          .firstWhere((p) => p.nama == 'Aqua 600 ml');
      expect(aqua.stok, 127); // 120 + 10 beli - 3 retur
      final sisa = await db.getReturnablePurchaseQuantities(purchaseId);
      expect(sisa[await aquaId()], 7);
      await disposePage(tester);
    });
  });

  group('retur penjualan', () {
    late int saleId;

    setUp(() async {
      saleId = await db.createSale(
        items: [
          SaleItemInput(
            productId: await aquaId(),
            nama: 'Aqua 600 ml',
            harga: 4000,
            jumlah: 5,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 20000,
      );
    });

    testWidgets('melebihi batas dijepit ke maksimal + pesan', (
      tester,
    ) async {
      await pumpPage(tester, SaleReturnFormPage(saleId: saleId));
      expect(jumlahReturField(), findsOneWidget);

      await tester.enterText(jumlahReturField(), '99');
      await pumpSettle(tester);
      expect(find.text('Maksimal 5'), findsOneWidget);
      // Total dihitung dari jumlah yang dijepit: 5 x 4000.
      expect(find.text('Rp 20.000'), findsOneWidget);
      final field = tester.widget<TextField>(jumlahReturField());
      expect(field.controller!.text, '5');
      await disposePage(tester);
    });

    testWidgets('simpan retur mengembalikan stok bila layak jual', (
      tester,
    ) async {
      await pumpPage(tester, SaleReturnFormPage(saleId: saleId));
      await tester.enterText(jumlahReturField(), '2');
      await pumpSettle(tester);
      await tester.tap(find.text('Simpan Retur'));
      await pumpSettle(tester);
      final aqua = (await db.select(db.products).get())
          .firstWhere((p) => p.nama == 'Aqua 600 ml');
      expect(aqua.stok, 117); // 120 - 5 jual + 2 retur layak jual
      final sisa = await db.getReturnableQuantities(saleId);
      expect(sisa[await aquaId()], 3);
      await disposePage(tester);
    });
  });
}
