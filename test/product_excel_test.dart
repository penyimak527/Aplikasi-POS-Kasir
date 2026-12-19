import 'dart:ffi';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/features/produk/product_excel.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

Uint8List _bangunExcel(List<List<Object>> baris) {
  final excel = Excel.createExcel();
  final sheet = excel['Produk'];
  for (final barisData in baris) {
    sheet.appendRow([
      for (final sel in barisData)
        switch (sel) {
          int n => IntCellValue(n),
          double d => DoubleCellValue(d),
          _ => TextCellValue(sel.toString()),
        },
    ]);
  }
  return Uint8List.fromList(excel.encode()!);
}

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('template punya header + 2 baris contoh yang valid', () {
    final bytes = buildTemplateProdukBytes();
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel['Produk'];
    expect(
      sheet.rows.first.map((s) => s?.value.toString()).toList(),
      containsAll([
        'Nama',
        'Harga Jual',
        'Kode/Barcode',
      ]),
    );
    final baris = parseProdukExcel(bytes);
    expect(baris.length, 2);
    expect(baris.every((b) => b.error == null), isTrue);
    final roti = baris.firstWhere((b) => b.nama == 'Roti Coklat');
    expect(roti.hargaJual, 5000);
    expect(roti.jenis, JenisProduk.dagangan);
    expect(roti.kode, '8991234567890');
    final jasa = baris.firstWhere((b) => b.nama == 'Jasa Fotokopi');
    expect(jasa.jenis, JenisProduk.jasa);
    expect(jasa.stok, 0);
  });

  test('parse melaporkan baris salah dengan nomor barisnya', () {
    final bytes = _bangunExcel([
      ['Nama', 'Kategori', 'Jenis', 'Satuan', 'Harga Jual', 'Harga Modal',
       'Stok', 'Stok Minimum', 'Kode/Barcode'],
      ['Roti Coklat', 'Roti', 'Barang', 'Pcs', 5000, 3500, 10, 2, '111'],
      ['', 'Roti', 'Barang', 'Pcs', 5000, 0, 0, 0, ''],
      ['Teh Botol', '', 'Minuman', 'Pcs', 4000, 0, 0, 0, ''],
      ['Gula', '', 'Barang', 'Kg', 'bukan-angka', 0, 0, 0, ''],
      ['Kopi', '', 'Barang', 'Pcs', 0, 0, 0, 0, ''],
      [],
      ['Aqua', '', 'Barang', 'Pcs', 4000, 0, 5, 1, '222'],
    ]);
    final baris = parseProdukExcel(bytes);
    // Baris kosong (baris 7) dilewati; 6 baris data tersisa.
    expect(baris.length, 6);
    expect(baris[0].error, isNull);
    expect(baris[1].baris, 3);
    expect(baris[1].error, contains('Nama kosong'));
    expect(baris[2].baris, 4);
    expect(baris[2].error, contains('Jenis tidak dikenal'));
    expect(baris[3].baris, 5);
    expect(baris[3].error, contains('Harga Jual bukan angka'));
    expect(baris[4].baris, 6);
    expect(baris[4].error, contains('lebih dari 0'));
    expect(baris[5].error, isNull);
    expect(baris[5].nama, 'Aqua');
  });

  test('import memasukkan yang benar, melaporkan gagal dan duplikat',
      () async {
    final bytes = _bangunExcel([
      ['Nama', 'Kategori', 'Jenis', 'Satuan', 'Harga Jual', 'Harga Modal',
       'Stok', 'Stok Minimum', 'Kode/Barcode'],
      ['Roti Coklat', 'Roti', 'Barang', 'Pcs', 5000, 3500, 10, 2, '111'],
      ['Teh Botol', 'Minuman', 'Barang', 'Pcs', 4000, 0, 5, 1, '222'],
      ['', 'Roti', 'Barang', 'Pcs', 5000, 0, 0, 0, ''],
    ]);
    final pertama = await importProdukExcel(db, bytes);
    expect(pertama.berhasil, 2);
    expect(pertama.gagal.length, 1);
    expect(pertama.gagal.first, contains('Baris 4'));
    expect(pertama.duplikat, isEmpty);

    final produk = await db.select(db.products).get();
    expect(produk.length, 2);
    expect(
      produk.map((p) => p.nama),
      containsAll(['Roti Coklat', 'Teh Botol']),
    );
    // Kategori baru dibuat otomatis.
    final kategori = await db.select(db.categories).get();
    expect(kategori.map((k) => k.nama), containsAll(['Roti', 'Minuman']));

    // Import kedua: semua duplikat (kode sama), tidak ada yang masuk.
    final kedua = await importProdukExcel(db, bytes);
    expect(kedua.berhasil, 0);
    expect(kedua.duplikat.length, 2);
    expect((await db.select(db.products).get()).length, 2);

    // Produk tanpa kode yang namanya sama juga duplikat.
    final tanpaKode = _bangunExcel([
      ['Nama', 'Kategori', 'Jenis', 'Satuan', 'Harga Jual', 'Harga Modal',
       'Stok', 'Stok Minimum', 'Kode/Barcode'],
      ['Roti Coklat', '', 'Barang', 'Pcs', 6000, 0, 0, 0, ''],
      ['Produk Baru', '', 'Barang', 'Pcs', 1000, 0, 0, 0, ''],
    ]);
    final ketiga = await importProdukExcel(db, tanpaKode);
    expect(ketiga.berhasil, 1);
    expect(ketiga.duplikat.length, 1);
    expect(ketiga.duplikat.first, contains('nama sudah ada'));
  });
}
