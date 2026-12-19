import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';

import 'seed_contoh.dart';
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

  Future<int> kasSaldo() async {
    final kas = await db.select(db.cashAccounts).getSingle();
    return kas.saldo;
  }

  group('penyesuaian stok', () {
    test('stok masuk menambah stok dan mencatat riwayat', () async {
      final stokBaru = await db.adjustStock(
        productId: (await produkByNama('Gula 1 kg')).id,
        jumlah: 5,
        jenis: 'masuk',
        catatan: 'Beli di pasar',
      );
      expect(stokBaru, 13); // 8 + 5
      final movements = await db.select(db.stockMovements).get();
      expect(movements.length, 1);
      expect(movements.first.jenis, 'masuk');
      expect(movements.first.stokSebelum, 8);
      expect(movements.first.stokSesudah, 13);
    });

    test('stok keluar mengurangi stok; melebihi stok ditolak', () async {
      final gula = await produkByNama('Gula 1 kg');
      final stokBaru = await db.adjustStock(
        productId: gula.id,
        jumlah: 3,
        jenis: 'keluar',
        catatan: 'Rusak',
      );
      expect(stokBaru, 5);
      expect(
        () => db.adjustStock(
          productId: gula.id,
          jumlah: 100,
          jenis: 'keluar',
        ),
        throwsStateError,
      );
      // Stok tetap 5: transaksi gagal tidak mengubah apa-apa.
      expect((await produkByNama('Gula 1 kg')).stok, 5);
    });

    test('penyesuaian mengatur stok ke jumlah absolut', () async {
      final roti = await produkByNama('Roti Coklat');
      final stokBaru = await db.adjustStock(
        productId: roti.id,
        jumlah: 40,
        jenis: 'penyesuaian',
        catatan: 'Opname',
      );
      expect(stokBaru, 40);
      final movement = await db.select(db.stockMovements).getSingle();
      expect(movement.jenis, 'penyesuaian');
      expect(movement.stokSebelum, 45);
      expect(movement.stokSesudah, 40);
    });

    test('jasa tidak bisa disesuaikan stoknya', () async {
      final jasa = await produkByNama('Jasa Fotokopi');
      expect(
        () => db.adjustStock(
          productId: jasa.id,
          jumlah: 5,
          jenis: 'masuk',
        ),
        throwsStateError,
      );
    });
  });

  group('pembelian', () {
    test('pembelian tunai menambah stok, mengurangi kas, nomor BLJ', () async {
      final aqua = await produkByNama('Aqua 600 ml');
      final purchaseId = await db.createPurchase(
        items: [
          PurchaseItemInput(
            productId: aqua.id,
            jumlah: 24,
            hargaBeli: 2800,
          ),
        ],
        metode: 'tunai',
        supplierNama: 'Supplier Sembako Jaya',
      );
      final purchase = await (db.select(
        db.purchases,
      )..where((p) => p.id.equals(purchaseId))).getSingle();
      expect(purchase.nomor.startsWith('BLJ-'), isTrue);
      expect(purchase.total, 67200);
      expect(purchase.statusBayar, 'lunas');

      expect((await produkByNama('Aqua 600 ml')).stok, 144); // 120 + 24
      expect((await produkByNama('Aqua 600 ml')).hargaModal, 2800);
      expect(await kasSaldo(), -67200); // kas awal 0

      final movements = await db.select(db.stockMovements).get();
      expect(movements.length, 1);
      expect(movements.first.jenis, 'pembelian');
      expect(movements.first.referensiId, purchase.nomor);
    });

    test('pembelian kredit membuat hutang supplier', () async {
      final indomie = await produkByNama('Indomie Goreng');
      final supplier = (await db.select(db.suppliers).get()).firstWhere(
        (s) => s.nama == 'Supplier Sembako Jaya',
      );
      final purchaseId = await db.createPurchase(
        items: [
          PurchaseItemInput(
            productId: indomie.id,
            jumlah: 10,
            hargaBeli: 2400,
          ),
        ],
        metode: 'kredit',
        supplierId: supplier.id,
      );
      final purchase = await (db.select(
        db.purchases,
      )..where((p) => p.id.equals(purchaseId))).getSingle();
      expect(purchase.statusBayar, 'belum_lunas');
      expect((await produkByNama('Indomie Goreng')).stok, 70);
      expect(await kasSaldo(), 0); // kredit tidak mengubah kas

      final debts = await db.select(db.debts).get();
      expect(debts.length, 1);
      expect(debts.first.tipe, 'hutang');
      expect(debts.first.total, 24000);
      expect(debts.first.sisa, 24000);
      expect(debts.first.kontakId, supplier.id);
      expect(debts.first.purchaseId, purchaseId);
    });

    test('supplier baru dibuat otomatis dari nama', () async {
      final teh = await produkByNama('Teh Botol');
      await db.createPurchase(
        items: [
          PurchaseItemInput(productId: teh.id, jumlah: 5, hargaBeli: 3000),
        ],
        metode: 'tunai',
        supplierNama: 'Supplier Baru XYZ',
      );
      final supplier = await (db.select(
        db.suppliers,
      )..where((s) => s.nama.equals('Supplier Baru XYZ'))).getSingle();
      expect(supplier.nama, 'Supplier Baru XYZ');
    });
  });

  group('produksi', () {
    test('produksi menambah stok dan menghitung harga modal', () async {
      final roti = await produkByNama('Roti Coklat');
      final productionId = await db.createProduction(
        productId: roti.id,
        jumlah: 20,
        totalBiaya: 60000,
      );
      final production = await (db.select(
        db.productions,
      )..where((p) => p.id.equals(productionId))).getSingle();
      expect(production.nomor.startsWith('PRD-'), isTrue);
      expect(production.hargaModalHasil, 3000); // 60000 / 20

      expect((await produkByNama('Roti Coklat')).stok, 65); // 45 + 20
      expect((await produkByNama('Roti Coklat')).hargaModal, 3000);

      final movements = await db.select(db.stockMovements).get();
      expect(movements.length, 1);
      expect(movements.first.jenis, 'produksi');
    });

    test('produksi tanpa biaya tidak mengubah harga modal', () async {
      final roti = await produkByNama('Roti Coklat');
      await db.createProduction(productId: roti.id, jumlah: 10);
      final rotiSesudah = await produkByNama('Roti Coklat');
      expect(rotiSesudah.stok, 55);
      expect(rotiSesudah.hargaModal, 3000); // tetap seperti seed
    });

    test('produksi ditolak untuk barang dagangan', () async {
      final aqua = await produkByNama('Aqua 600 ml');
      expect(
        () => db.createProduction(productId: aqua.id, jumlah: 10),
        throwsStateError,
      );
      expect((await produkByNama('Aqua 600 ml')).stok, 120);
    });
  });

  group('retur penjualan', () {
    Future<int> buatPenjualanTunai() async {
      final roti = await produkByNama('Roti Coklat');
      return db.createSale(
        items: [
          SaleItemInput(
            productId: roti.id,
            nama: roti.nama,
            harga: roti.hargaJual,
            jumlah: 4,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 20000,
      );
    }

    test('retur layak jual mengembalikan stok dan kas', () async {
      final saleId = await buatPenjualanTunai();
      expect((await produkByNama('Roti Coklat')).stok, 41);
      expect(await kasSaldo(), 20000);

      final roti = await produkByNama('Roti Coklat');
      final returnId = await db.createSaleReturn(
        saleId: saleId,
        items: [
          ReturnItemInput(productId: roti.id, jumlah: 1, layakJual: true),
        ],
        alasan: 'Roti penyok',
      );
      final retur = await (db.select(
        db.returns,
      )..where((r) => r.id.equals(returnId))).getSingle();
      expect(retur.total, 5000);
      expect(retur.kondisi, 'layak_jual');
      expect(retur.alasan, 'Roti penyok');

      expect((await produkByNama('Roti Coklat')).stok, 42);
      expect(await kasSaldo(), 15000); // 20000 - 5000

      // Penjualan asli tetap tersimpan dengan status selesai
      // (baru sebagian diretur).
      final sale = await (db.select(
        db.sales,
      )..where((s) => s.id.equals(saleId))).getSingle();
      expect(sale.status, 'selesai');
    });

    test('retur rusak tidak mengembalikan stok', () async {
      final saleId = await buatPenjualanTunai();
      final roti = await produkByNama('Roti Coklat');
      await db.createSaleReturn(
        saleId: saleId,
        items: [
          ReturnItemInput(productId: roti.id, jumlah: 2, layakJual: false),
        ],
        alasan: 'Basi',
      );
      expect((await produkByNama('Roti Coklat')).stok, 41);
      // Tetap ada catatan retur (barang rusak tercatat).
      final items = await db.select(db.returnItems).get();
      expect(items.length, 1);
      expect(items.first.layakJual, isFalse);
      // Kas tetap dikurangi karena uang kembali ke pelanggan.
      expect(await kasSaldo(), 10000);
    });

    test('retur melebihi jumlah yang bisa diretur ditolak', () async {
      final saleId = await buatPenjualanTunai();
      final roti = await produkByNama('Roti Coklat');
      expect(
        () => db.createSaleReturn(
          saleId: saleId,
          items: [
            ReturnItemInput(productId: roti.id, jumlah: 5),
          ],
        ),
        throwsStateError,
      );
      // Retur sebagian lalu melebihi sisa juga ditolak.
      await db.createSaleReturn(
        saleId: saleId,
        items: [
          ReturnItemInput(productId: roti.id, jumlah: 3),
        ],
      );
      expect(
        () => db.createSaleReturn(
          saleId: saleId,
          items: [
            ReturnItemInput(productId: roti.id, jumlah: 2),
          ],
        ),
        throwsStateError,
      );
      expect((await db.select(db.returns).get()).length, 1);
    });

    test('retur seluruh item mengubah status penjualan menjadi retur',
        () async {
      final saleId = await buatPenjualanTunai();
      final roti = await produkByNama('Roti Coklat');
      await db.createSaleReturn(
        saleId: saleId,
        items: [
          ReturnItemInput(productId: roti.id, jumlah: 4),
        ],
      );
      final sale = await (db.select(
        db.sales,
      )..where((s) => s.id.equals(saleId))).getSingle();
      expect(sale.status, 'retur');
      expect((await produkByNama('Roti Coklat')).stok, 45);
    });

    test('retur penjualan kredit mengurangi piutang', () async {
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
        metode: 'kredit',
        pelangganNama: 'Budi',
      );
      await db.createSaleReturn(
        saleId: saleId,
        items: [
          ReturnItemInput(productId: roti.id, jumlah: 1),
        ],
      );
      final debt = await db.select(db.debts).getSingle();
      expect(debt.sisa, 5000); // 10000 - 5000
      expect(debt.status, 'belum_lunas');
    });
  });

  group('retur pembelian', () {
    test('retur pembelian kredit mengurangi stok dan hutang', () async {
      final aqua = await produkByNama('Aqua 600 ml');
      final purchaseId = await db.createPurchase(
        items: [
          PurchaseItemInput(
            productId: aqua.id,
            jumlah: 10,
            hargaBeli: 2800,
          ),
        ],
        metode: 'kredit',
        supplierNama: 'Supplier Sembako Jaya',
      );
      expect((await produkByNama('Aqua 600 ml')).stok, 130);

      final returnId = await db.createPurchaseReturn(
        purchaseId: purchaseId,
        items: [
          PurchaseReturnItemInput(productId: aqua.id, jumlah: 4),
        ],
        alasan: 'Ada yang bocor',
      );
      final retur = await (db.select(
        db.purchaseReturns,
      )..where((r) => r.id.equals(returnId))).getSingle();
      expect(retur.total, 11200); // 4 x 2800

      expect((await produkByNama('Aqua 600 ml')).stok, 126);
      final debt = await db.select(db.debts).getSingle();
      expect(debt.sisa, 16800); // 28000 - 11200

      final movements = await db.select(db.stockMovements).get();
      expect(
        movements.map((m) => m.jenis),
        ['pembelian', 'retur_pembelian'],
      );
    });

    test('retur pembelian melebihi jumlah dibeli ditolak', () async {
      final teh = await produkByNama('Teh Botol');
      final purchaseId = await db.createPurchase(
        items: [
          PurchaseItemInput(productId: teh.id, jumlah: 5, hargaBeli: 3000),
        ],
        metode: 'tunai',
        supplierNama: 'Supplier Sembako Jaya',
      );
      expect(
        () => db.createPurchaseReturn(
          purchaseId: purchaseId,
          items: [
            PurchaseReturnItemInput(productId: teh.id, jumlah: 6),
          ],
        ),
        throwsStateError,
      );
      expect(await db.select(db.purchaseReturns).get(), isEmpty);
      expect((await produkByNama('Teh Botol')).stok, 53);
    });
  });
}
