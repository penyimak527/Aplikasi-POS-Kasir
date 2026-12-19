import 'dart:ffi' hide Size;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';

import 'seed_contoh.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/main.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  testWidgets(
    'aplikasi penuh di /kasir (HP 369px): panel keranjang horizontal',
    (tester) async {
      tester.view.physicalSize = const Size(738, 1599);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await seedContoh(db);
      // Sengaja tidak memanggil db.close(): menutup Drift selagi
      // StreamProvider masih berlangganan membuat test menggantung.
      // Database in-memory ikut terbuang bersama test.

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const PosKasirApp(),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      // Beranda dulu, lalu pindah ke tab Kasir lewat ikon nav bar
      // (teks 'Kasir' ada dua: judul AppBar dan label nav bar).
      expect(find.text('Beranda'), findsWidgets);
      await tester.tap(find.byIcon(Icons.point_of_sale_outlined));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      final summaryFinder = find.textContaining('Keranjang (0)');
      expect(summaryFinder, findsOneWidget);
      final summarySize = tester.getSize(summaryFinder);
      // ignore: avoid_print
      print('ukuran teks ringkasan (full app): $summarySize');
      expect(summarySize.width, greaterThan(100));
      expect(summarySize.height, lessThan(80));
      expect(find.text('Bayar'), findsOneWidget);

      // Dispose scope selagi test masih berjalan (lihat catatan di
      // kasir_panel_test.dart soal Timer(0) Drift).
      await tester.pumpWidget(Container());
      // Maju sedikit supaya Timer(0) Drift ikut jalan.
      await tester.pump(const Duration(milliseconds: 100));
    },
  );
}
