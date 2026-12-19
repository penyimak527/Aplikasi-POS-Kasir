import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/shared/widgets/product_picker_field.dart';

/// Test widget pemilih produk bersama (5 pertama + cari).
void main() {
  Product produk(int id, String nama) {
    return Product(
      id: id,
      nama: nama,
      kode: null,
      kategoriId: null,
      jenis: JenisProduk.dagangan,
      satuan: 'Pcs',
      hargaModal: 1000,
      hargaJual: 2000,
      stok: 10,
      stokMinimum: 2,
      foto: null,
      aktif: true,
      dibuatPada: DateTime(2026, 1, 1),
    );
  }

  Future<void> pumpPicker(
    WidgetTester tester, {
    required List<Product> daftar,
    required ValueChanged<int?> onChanged,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            child: ListView(
              children: [
                ProductPickerField(
                  produk: daftar,
                  onChanged: onChanged,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('menampilkan 5 produk pertama saja', (tester) async {
    final daftar = [
      for (var i = 1; i <= 7; i++) produk(i, 'Produk $i'),
    ];
    await pumpPicker(tester, daftar: daftar, onChanged: (_) {});
    for (var i = 1; i <= 5; i++) {
      expect(find.text('Produk $i'), findsOneWidget);
    }
    expect(find.text('Produk 6'), findsNothing);
    expect(find.text('Produk 7'), findsNothing);
    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('cari memfilter daftar dan pilih mengisi produk', (
    tester,
  ) async {
    final daftar = [
      for (var i = 1; i <= 7; i++) produk(i, 'Produk $i'),
    ];
    int? terpilih;
    await pumpPicker(
      tester,
      daftar: daftar,
      onChanged: (value) => terpilih = value,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Cari produk'),
      '6',
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Produk 6'), findsOneWidget);
    expect(find.text('Produk 1'), findsNothing);

    await tester.tap(find.text('Produk 6'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(terpilih, 6);
    expect(find.textContaining('Dipilih: Produk 6'), findsOneWidget);

    // Pencarian dikosongkan -> kembali ke 5 pertama.
    await tester.enterText(
      find.widgetWithText(TextField, 'Cari produk'),
      '',
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Produk 1'), findsOneWidget);
    expect(find.text('Produk 6'), findsNothing);
    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('pencarian tanpa hasil menampilkan pesan', (tester) async {
    final daftar = [produk(1, 'Kopi'), produk(2, 'Gula')];
    await pumpPicker(tester, daftar: daftar, onChanged: (_) {});
    await tester.enterText(
      find.widgetWithText(TextField, 'Cari produk'),
      'zzz',
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.text('Tidak ada produk yang cocok dengan pencarian.'),
      findsOneWidget,
    );
    await tester.pumpWidget(Container());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
