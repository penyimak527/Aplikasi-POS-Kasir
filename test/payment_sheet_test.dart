import 'dart:ffi' hide Size;

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/data/database/database_provider.dart';
import 'package:pos_kasir/features/kasir/kasir_provider.dart';
import 'package:pos_kasir/features/kasir/payment_sheet.dart';
import 'package:sqlite3/src/ffi/load_library.dart';


/// Produk uji pengganti data seed (seedIfEmpty kini tidak lagi
/// mengisi produk contoh): Roti Coklat Rp 5.000, stok 45.
Future<Product> _tambahRoti(AppDatabase db) async {
  final kategoriId = await db
      .into(db.categories)
      .insert(CategoriesCompanion.insert(nama: 'Roti'));
  final id = await db.into(db.products).insert(
    ProductsCompanion.insert(
      nama: 'Roti Coklat',
      kategoriId: Value(kategoriId),
      jenis: const Value(JenisProduk.produksi),
      satuan: const Value('Pcs'),
      hargaModal: const Value(3000),
      hargaJual: 5000,
      stok: const Value(45),
      stokMinimum: const Value(10),
    ),
  );
  return (await db.select(db.products).get()).firstWhere((p) => p.id == id);
}

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  testWidgets(
    'QRIS: tombol Sudah Dibayar dulu, baru kolom nominal + Simpan',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      final roti = await _tambahRoti(db);
      container.read(cartProvider.notifier).add(roti);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentSheet()),
          ),
        ),
      );
      // Jangan pakai pumpAndSettle: stream Drift bisa terus memicu frame.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      // Default tunai: kolom nominal langsung ada, terisi otomatis total.
      expect(find.text('Uang Diterima (Rp) *'), findsOneWidget);
      expect(find.text('5.000'), findsOneWidget);
      expect(find.text('Simpan • Rp 5.000'), findsOneWidget);

      // Pilih QRIS: muncul kartu QRIS + tombol Sudah Dibayar,
      // kolom nominal dan Simpan belum ada.
      await tester.tap(find.text('QRIS'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Sudah Dibayar'), findsOneWidget);
      expect(find.text('Uang Diterima (Rp) *'), findsNothing);
      expect(find.text('Simpan • Rp 5.000'), findsNothing);
      // Belum ada gambar QRIS: tampil arahan, bukan gambar.
      expect(
        find.textContaining('scan QRIS yang ditempel di kasir'),
        findsOneWidget,
      );

      // Konfirmasi: kolom nominal + Simpan muncul.
      await tester.ensureVisible(find.text('Sudah Dibayar'));
      await tester.tap(find.text('Sudah Dibayar'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Uang Diterima (Rp) *'), findsOneWidget);
      expect(find.text('Simpan • Rp 5.000'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );

  testWidgets(
    'Transfer tanpa rekening: tampil total saja + tombol Sudah Dibayar',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      final roti = await _tambahRoti(db);
      container.read(cartProvider.notifier).add(roti);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentSheet()),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      await tester.tap(find.text('Transfer'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Sudah Dibayar'), findsOneWidget);
      expect(
        find.textContaining('Belum ada rekening yang diatur'),
        findsOneWidget,
      );
      expect(find.text('Uang Diterima (Rp) *'), findsNothing);

      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );

  testWidgets(
    'Urutan field baru: pelanggan, telp, alamat, metode, total, uang, kembalian',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      final roti = await _tambahRoti(db);
      container.read(cartProvider.notifier).add(roti);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentSheet()),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      // Total bayar hanya muncul sekali (tunai, tanpa kartu QRIS/Transfer).
      expect(find.text('Total Bayar'), findsOneWidget);
      double dy(String teks) => tester.getCenter(find.text(teks)).dy;
      final urutan = [
        dy('Pelanggan (opsional)'),
        dy('No. Telp (opsional)'),
        dy('Alamat (opsional)'),
        dy('Metode Pembayaran'),
        dy('Total Bayar'),
        dy('Uang Diterima (Rp) *'),
        dy('Kembalian'),
      ];
      for (var i = 0; i < urutan.length - 1; i++) {
        expect(
          urutan[i],
          lessThan(urutan[i + 1]),
          reason: 'Field ke-$i harus tampil di atas field ke-${i + 1}',
        );
      }

      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );

  testWidgets(
    'Hutang pelanggan: nama cocok menampilkan piutang, nama lain tidak',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final roti = await _tambahRoti(db);
      // Penjualan kredit untuk Budi tanpa uang muka -> piutang Rp 5.000.
      await db.createSale(
        items: [
          SaleItemInput(
            productId: roti.id,
            nama: 'Roti Coklat',
            harga: 5000,
            jumlah: 1,
          ),
        ],
        diskon: 0,
        metode: 'kredit',
        pelangganNama: 'Budi',
      );
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      container.read(cartProvider.notifier).add(roti);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentSheet()),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      final pelangganField = find.widgetWithText(
        TextField,
        'Pelanggan (opsional)',
      );
      expect(find.textContaining('Piutang pelanggan ini'), findsNothing);

      await tester.enterText(pelangganField, 'Budi');
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Piutang pelanggan ini: Rp 5.000'), findsOneWidget);

      // Nama lain yang tidak punya piutang: tidak tampil apa-apa.
      await tester.enterText(pelangganField, 'BudiX');
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.textContaining('Piutang pelanggan ini'), findsNothing);

      // Cocok tanpa membedakan huruf besar/kecil.
      await tester.enterText(pelangganField, 'budi');
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Piutang pelanggan ini: Rp 5.000'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );

  testWidgets(
    'Kartu Transfer menampilkan "Nama: " bukan "a.n."',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db
          .into(db.rekening)
          .insert(
            RekeningCompanion.insert(
              bank: 'BCA',
              nomor: '1234567890',
              atasNama: const Value('Zak'),
            ),
          );
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      final roti = await _tambahRoti(db);
      container.read(cartProvider.notifier).add(roti);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentSheet()),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      await tester.tap(find.text('Transfer'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.tap(find.text('BCA — 1234567890'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Nama: Zak'), findsOneWidget);
      expect(find.textContaining('a.n.'), findsNothing);

      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );

  testWidgets(
    'Simpan mengirim no telp dan alamat pelanggan ke createSale',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      final roti = await _tambahRoti(db);
      container.read(cartProvider.notifier).add(roti);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const Scaffold(body: PaymentSheet()),
                      ),
                    ),
                    child: const Text('Buka'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      await tester.tap(find.text('Buka'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      await tester.enterText(
        find.widgetWithText(TextField, 'Pelanggan (opsional)'),
        'Citra',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'No. Telp (opsional)'),
        '08123456789',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Alamat (opsional)'),
        'Jl. Mawar 1',
      );
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      await tester.ensureVisible(find.text('Simpan • Rp 5.000'));
      await tester.tap(find.text('Simpan • Rp 5.000'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      final pelanggan = await (db.select(db.customers)
            ..where((c) => c.nama.equals('Citra')))
          .getSingleOrNull();
      expect(pelanggan, isNotNull);
      expect(pelanggan!.telepon, '08123456789');
      expect(pelanggan.alamat, 'Jl. Mawar 1');

      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );

  testWidgets(
    'Kredit: kolom nominal berlabel Uang Muka dan terisi 0',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1536);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      final roti = await _tambahRoti(db);
      container.read(cartProvider.notifier).add(roti);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: PaymentSheet()),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      await tester.tap(find.text('Kredit'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Uang Muka (Rp, boleh 0)'), findsOneWidget);
      expect(find.text('0'), findsWidgets);

      await tester.pumpWidget(Container());
      await tester.pump(const Duration(milliseconds: 100));
    },
  );
}
