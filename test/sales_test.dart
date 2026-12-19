import 'dart:ffi';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';

import 'seed_contoh.dart';
import 'package:pos_kasir/features/kasir/receipt.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

void main() {
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedContoh(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<Product> produkByNama(String nama) async {
    final products = await db.select(db.products).get();
    return products.firstWhere((p) => p.nama == nama);
  }

  test('penjualan tunai mengurangi stok dan menambah saldo kas', () async {
    final roti = await produkByNama('Roti Coklat');
    final saleId = await db.createSale(
      items: [
        SaleItemInput(
          productId: roti.id,
          nama: roti.nama,
          harga: roti.hargaJual,
          jumlah: 2,
        ),
      ],
      diskon: 0,
      metode: 'tunai',
      uangDiterima: 10000,
    );

    final sale = await (db.select(
      db.sales,
    )..where((s) => s.id.equals(saleId))).getSingle();
    expect(sale.total, 10000);
    expect(sale.kembalian, 0);
    expect(sale.nomor.startsWith('TRX-'), isTrue);

    final rotiSesudah = await produkByNama('Roti Coklat');
    expect(rotiSesudah.stok, 43); // 45 - 2

    final items = await db.getSaleItems(saleId);
    expect(items.length, 1);
    expect(items.first.namaSnapshot, 'Roti Coklat');
    expect(items.first.hargaSnapshot, 5000);

    final kas = await db.select(db.cashAccounts).getSingle();
    expect(kas.saldo, 10000);

    final movements = await db.select(db.stockMovements).get();
    expect(movements.length, 1);
    expect(movements.first.jenis, 'penjualan');
    expect(movements.first.stokSebelum, 45);
    expect(movements.first.stokSesudah, 43);
  });

  test('snapshot harga tidak berubah saat harga produk diedit', () async {
    final roti = await produkByNama('Roti Coklat');
    final saleId = await db.createSale(
      items: [
        SaleItemInput(
          productId: roti.id,
          nama: roti.nama,
          harga: roti.hargaJual,
          jumlah: 1,
        ),
      ],
      diskon: 0,
      metode: 'tunai',
      uangDiterima: 5000,
    );

    await db.updateProduct(
      roti.id,
      const ProductsCompanion(hargaJual: Value(6000)),
    );
    final items = await db.getSaleItems(saleId);
    expect(items.first.hargaSnapshot, 5000);
    expect(items.first.subtotal, 5000);
  });

  test('jasa dijual tanpa mengurangi stok', () async {
    final jasa = await produkByNama('Jasa Fotokopi');
    await db.createSale(
      items: [
        SaleItemInput(
          productId: jasa.id,
          nama: jasa.nama,
          harga: jasa.hargaJual,
          jumlah: 10,
        ),
      ],
      diskon: 0,
      metode: 'tunai',
      uangDiterima: 5000,
    );
    final jasaSesudah = await produkByNama('Jasa Fotokopi');
    expect(jasaSesudah.stok, 0);
    expect(await db.select(db.stockMovements).get(), isEmpty);
  });

  test('penjualan kredit dicatat sebagai piutang', () async {
    final roti = await produkByNama('Roti Coklat');
    final saleId = await db.createSale(
      items: [
        SaleItemInput(
          productId: roti.id,
          nama: roti.nama,
          harga: roti.hargaJual,
          jumlah: 1,
        ),
      ],
      diskon: 500,
      metode: 'kredit',
      pelangganNama: 'Budi',
    );
    final sale = await (db.select(
      db.sales,
    )..where((s) => s.id.equals(saleId))).getSingle();
    expect(sale.total, 4500);

    final debts = await db.select(db.debts).get();
    expect(debts.length, 1);
    expect(debts.first.tipe, 'piutang');
    expect(debts.first.total, 4500);
    expect(debts.first.sisa, 4500);
    expect(debts.first.status, 'belum_lunas');

    final pelanggan = await (db.select(
      db.customers,
    )..where((c) => c.nama.equals('Budi'))).getSingle();
    expect(debts.first.kontakId, pelanggan.id);

    // Kredit tidak menambah saldo kas.
    final kas = await db.select(db.cashAccounts).getSingle();
    expect(kas.saldo, 0);
  });

  test('uang diterima kurang dari total ditolak', () async {
    final roti = await produkByNama('Roti Coklat');
    expect(
      () => db.createSale(
        items: [
          SaleItemInput(
            productId: roti.id,
            nama: roti.nama,
            harga: roti.hargaJual,
            jumlah: 1,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 4000,
      ),
      throwsStateError,
    );
  });

  test('stok tidak mencukupi ditolak', () async {
    final gula = await produkByNama('Gula 1 kg'); // stok 8
    expect(
      () => db.createSale(
        items: [
          SaleItemInput(
            productId: gula.id,
            nama: gula.nama,
            harga: gula.hargaJual,
            jumlah: 9,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 200000,
      ),
      throwsStateError,
    );
    // Tidak ada penjualan yang tersimpan.
    expect(await db.select(db.sales).get(), isEmpty);
  });

  test('pembatalan mengembalikan stok dan saldo kas', () async {
    final roti = await produkByNama('Roti Coklat');
    final saleId = await db.createSale(
      items: [
        SaleItemInput(
          productId: roti.id,
          nama: roti.nama,
          harga: roti.hargaJual,
          jumlah: 2,
        ),
      ],
      diskon: 0,
      metode: 'tunai',
      uangDiterima: 15000,
    );
    await db.cancelSale(saleId);

    final sale = await (db.select(
      db.sales,
    )..where((s) => s.id.equals(saleId))).getSingle();
    expect(sale.status, 'batal');

    final rotiSesudah = await produkByNama('Roti Coklat');
    expect(rotiSesudah.stok, 45);

    final kas = await db.select(db.cashAccounts).getSingle();
    expect(kas.saldo, 0);

    final movements = await db.select(db.stockMovements).get();
    expect(movements.map((m) => m.jenis), ['penjualan', 'pembatalan']);

    // Membatalkan dua kali ditolak.
    expect(() => db.cancelSale(saleId), throwsStateError);
  });

  test('struk berisi nomor, item, total, dan kembalian', () async {
    final roti = await produkByNama('Roti Coklat');
    final saleId = await db.createSale(
      items: [
        SaleItemInput(
          productId: roti.id,
          nama: roti.nama,
          harga: roti.hargaJual,
          jumlah: 2,
        ),
      ],
      diskon: 1000,
      metode: 'tunai',
      uangDiterima: 20000,
      pelangganNama: 'Ani',
    );
    final detail = await db.getSaleWithItems(saleId);
    final teks = buildReceiptText(
      tokoNama: 'Toko Serba Ada',
      sale: detail.sale,
      items: detail.items,
      pelangganNama: 'Ani',
    );
    expect(teks, contains('Toko Serba Ada'));
    expect(teks, contains(detail.sale.nomor));
    expect(teks, contains('Roti Coklat x2'));
    expect(teks, contains('Rp 10.000')); // subtotal
    expect(teks, contains('Rp 9.000')); // total setelah diskon
    expect(teks, contains('Rp 11.000')); // kembalian
    expect(teks, contains('Pelanggan: Ani'));
  });
}
