import 'dart:ffi';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:sqlite3/src/ffi/load_library.dart';

void main() {
  // Di VM Linux ini pustaka sistem bernama libsqlite3.so.0 (tanpa
  // symlink .so). Arahkan loader sqlite3 ke sana khusus untuk test.
  // Di Android hal ini tidak diperlukan: sqlite3_flutter_libs
  // sudah membundel pustakanya sendiri di dalam APK.
  setUpAll(() {
    open.overrideForAll(() => DynamicLibrary.open('libsqlite3.so.0'));
  });

  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  // Sengaja tidak memanggil db.close(): database in-memory ikut
  // terbuang bersama test.

  Future<int> buatProduk({
    String nama = 'Roti Coklat',
    String jenis = JenisProduk.produksi,
    int hargaJual = 5000,
    int hargaModal = 3000,
    double stok = 10,
    double stokMinimum = 0,
  }) {
    return db.into(db.products).insert(
      ProductsCompanion.insert(
        nama: nama,
        jenis: Value(jenis),
        hargaModal: Value(hargaModal),
        hargaJual: hargaJual,
        stok: Value(stok),
        stokMinimum: Value(stokMinimum),
      ),
    );
  }

  group('seed baru (skema v5)', () {
    test('DB fresh hanya berisi akun Kas + settings, tanpa data contoh',
        () async {
      await db.seedIfEmpty();
      expect(await db.select(db.products).get(), isEmpty);
      expect(await db.select(db.categories).get(), isEmpty);
      expect(await db.select(db.suppliers).get(), isEmpty);
      expect(await db.select(db.users).get(), isEmpty);

      final akun = await db.select(db.cashAccounts).get();
      expect(akun.length, 1);
      expect(akun.first.nama, 'Kas');
      expect(akun.first.saldo, 0);

      expect(await db.getSetting('toko_nama'), 'Toko Serba Ada');
      expect(await db.getSetting('tema'), 'system');
    });

    test('seed idempotent dan tidak menimpa pengaturan yang diubah Bos',
        () async {
      await db.seedIfEmpty();
      await db.upsertSetting('toko_nama', 'Toko Bos');
      await db.upsertSetting('tema', 'dark');
      await db.seedIfEmpty();
      await db.seedIfEmpty();

      expect((await db.select(db.cashAccounts).get()).length, 1);
      expect(await db.getSetting('toko_nama'), 'Toko Bos');
      expect(await db.getSetting('tema'), 'dark');
      expect(await db.select(db.products).get(), isEmpty);
    });

    test('seed tetap menjamin Kas + settings walau produk sudah ada',
        () async {
      await buatProduk();
      await db.seedIfEmpty();
      expect((await db.select(db.cashAccounts).get()).length, 1);
      expect(await db.getSetting('toko_nama'), 'Toko Serba Ada');
      expect((await db.select(db.products).get()).length, 1);
    });
  });

  test('stok menipis: produk dengan stok <= minimum masuk daftar', () async {
    await buatProduk(nama: 'Gula', stok: 8, stokMinimum: 10);
    await buatProduk(nama: 'Aqua', stok: 120, stokMinimum: 20);
    final lowStock = await db.watchLowStockProducts().first;
    expect(lowStock.map((p) => p.nama), contains('Gula'));
    expect(lowStock.map((p) => p.nama), isNot(contains('Aqua')));
  });

  test('pengaturan tema bisa disimpan dan dibaca kembali', () async {
    await db.upsertSetting('tema', 'dark');
    expect(await db.getSetting('tema'), 'dark');
    await db.upsertSetting('tema', 'light');
    expect(await db.getSetting('tema'), 'light');
  });

  group('skema v5', () {
    test('schemaVersion adalah 5', () {
      expect(db.schemaVersion, 5);
    });

    test('namaSnapshot terisi di semua jalur insert riwayat', () async {
      final rotiId = await buatProduk(stok: 100);

      final purchaseId = await db.createPurchase(
        items: [
          PurchaseItemInput(productId: rotiId, jumlah: 10, hargaBeli: 3000),
        ],
        metode: 'tunai',
      );
      final purchaseItems = await db.getPurchaseItems(purchaseId);
      expect(purchaseItems.first.namaSnapshot, 'Roti Coklat');

      final saleId = await db.createSale(
        items: [
          SaleItemInput(
            productId: rotiId,
            nama: 'Roti Coklat',
            harga: 5000,
            jumlah: 2,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 10000,
      );
      final saleReturnId = await db.createSaleReturn(
        saleId: saleId,
        items: [ReturnItemInput(productId: rotiId, jumlah: 1)],
      );
      final returnItems = await db.getReturnItems(saleReturnId);
      expect(returnItems.first.namaSnapshot, 'Roti Coklat');

      final purchaseReturnId = await db.createPurchaseReturn(
        purchaseId: purchaseId,
        items: [PurchaseReturnItemInput(productId: rotiId, jumlah: 1)],
      );
      final purchaseReturnItems = await db.getPurchaseReturnItems(
        purchaseReturnId,
      );
      expect(purchaseReturnItems.first.namaSnapshot, 'Roti Coklat');

      final movements = await db.select(db.stockMovements).get();
      expect(movements, isNotEmpty);
      expect(
        movements.map((m) => m.namaSnapshot).toSet(),
        {'Roti Coklat'},
      );
    });

    test('createProduction menyimpan namaSnapshot dan kedaluwarsa',
        () async {
      final rotiId = await buatProduk(stok: 0);
      final exp = DateTime(2027, 1, 15);
      final productionId = await db.createProduction(
        productId: rotiId,
        jumlah: 20,
        totalBiaya: 60000,
        kedaluwarsa: exp,
      );
      final produksi = await (db.select(
        db.productions,
      )..where((p) => p.id.equals(productionId))).getSingle();
      expect(produksi.namaSnapshot, 'Roti Coklat');
      expect(produksi.kedaluwarsa, exp);

      final tanpaExpId = await db.createProduction(
        productId: rotiId,
        jumlah: 5,
      );
      final tanpaExp = await (db.select(
        db.productions,
      )..where((p) => p.id.equals(tanpaExpId))).getSingle();
      expect(tanpaExp.kedaluwarsa, isNull);
    });
  });

  group('migrasi v4 -> v5', () {
    test('kolom baru ditambah dan namaSnapshot di-backfill', () async {
      // Bangun skema v4 minimal secara manual (tanpa kolom baru),
      // isi beberapa baris, lalu buka lewat AppDatabase supaya
      // onUpgrade v4 -> v5 berjalan. Callback setup NativeDatabase
      // dieksekusi saat executor dibuka, SEBELUM migrasi Drift.
      final executor = NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE products ('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, nama TEXT NOT NULL)',
          );
          raw.execute(
            'CREATE TABLE purchases ('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'nomor TEXT NOT NULL UNIQUE, supplier_id INTEGER, '
            "tanggal INTEGER NOT NULL DEFAULT (strftime('%s', 'now')), "
            "total INTEGER NOT NULL, metode TEXT NOT NULL DEFAULT 'tunai', "
            "status_bayar TEXT NOT NULL DEFAULT 'lunas', "
            "status_terima TEXT NOT NULL DEFAULT 'diterima')",
          );
          raw.execute(
            'CREATE TABLE purchase_items ('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'purchase_id INTEGER NOT NULL REFERENCES purchases (id), '
            'product_id INTEGER REFERENCES products (id), '
            'jumlah REAL NOT NULL, harga_beli INTEGER NOT NULL, '
            'subtotal INTEGER NOT NULL)',
          );
          raw.execute(
            'CREATE TABLE return_items ('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'return_id INTEGER NOT NULL, '
            'product_id INTEGER REFERENCES products (id), '
            'jumlah REAL NOT NULL, '
            'layak_jual INTEGER NOT NULL DEFAULT 1)',
          );
          raw.execute(
            'CREATE TABLE purchase_return_items ('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'purchase_return_id INTEGER NOT NULL, '
            'product_id INTEGER REFERENCES products (id), '
            'jumlah REAL NOT NULL)',
          );
          raw.execute(
            'CREATE TABLE productions ('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'nomor TEXT NOT NULL UNIQUE, '
            'product_id INTEGER NOT NULL REFERENCES products (id), '
            'jumlah REAL NOT NULL, '
            "tanggal INTEGER NOT NULL DEFAULT (strftime('%s', 'now')), "
            'total_biaya INTEGER, harga_modal_hasil INTEGER)',
          );
          raw.execute(
            'CREATE TABLE stock_movements ('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'product_id INTEGER NOT NULL REFERENCES products (id), '
            'jenis TEXT NOT NULL, jumlah REAL NOT NULL, '
            'stok_sebelum REAL NOT NULL, stok_sesudah REAL NOT NULL, '
            'referensi_id TEXT, '
            "tanggal INTEGER NOT NULL DEFAULT (strftime('%s', 'now')), "
            'catatan TEXT)',
          );
          raw.execute(
            "INSERT INTO products (id, nama) VALUES (1, 'Roti Coklat')",
          );
          raw.execute(
            "INSERT INTO purchases (id, nomor, total) "
            "VALUES (1, 'BLJ-260101-0001', 30000)",
          );
          raw.execute(
            'INSERT INTO purchase_items '
            '(purchase_id, product_id, jumlah, harga_beli, subtotal) '
            'VALUES (1, 1, 10, 3000, 30000)',
          );
          // Baris yang produknya sudah tidak ada (id 999).
          raw.execute(
            'INSERT INTO purchase_items '
            '(purchase_id, product_id, jumlah, harga_beli, subtotal) '
            'VALUES (1, 999, 2, 3000, 6000)',
          );
          raw.execute(
            'INSERT INTO return_items '
            '(return_id, product_id, jumlah) VALUES (1, 1, 1)',
          );
          raw.execute(
            'INSERT INTO purchase_return_items '
            '(purchase_return_id, product_id, jumlah) VALUES (1, 1, 1)',
          );
          raw.execute(
            "INSERT INTO productions (nomor, product_id, jumlah) "
            "VALUES ('PRD-260101-0001', 1, 20)",
          );
          raw.execute(
            'INSERT INTO stock_movements '
            '(product_id, jenis, jumlah, stok_sebelum, stok_sesudah) '
            "VALUES (1, 'pembelian', 10, 0, 10)",
          );
          raw.execute('PRAGMA user_version = 4');
        },
      );
      final migratedDb = AppDatabase.forTesting(executor);

      final items = await migratedDb.select(migratedDb.purchaseItems).get();
      expect(items.length, 2);
      expect(items.first.namaSnapshot, 'Roti Coklat');
      expect(items.last.namaSnapshot, 'Produk dihapus');

      final retur = await migratedDb.select(migratedDb.returnItems).get();
      expect(retur.single.namaSnapshot, 'Roti Coklat');

      final returBeli = await migratedDb
          .select(migratedDb.purchaseReturnItems)
          .get();
      expect(returBeli.single.namaSnapshot, 'Roti Coklat');

      final produksi = await migratedDb.select(migratedDb.productions).get();
      expect(produksi.single.namaSnapshot, 'Roti Coklat');
      expect(produksi.single.kedaluwarsa, isNull);

      final gerakan = await migratedDb.select(migratedDb.stockMovements).get();
      expect(gerakan.single.namaSnapshot, 'Roti Coklat');
    });
  });

  group('deleteProduct', () {
    test('barang dengan stok > 0 ditolak', () async {
      final id = await buatProduk(stok: 5);
      expect(() => db.deleteProduct(id), throwsStateError);
      final masihAda = await (db.select(
        db.products,
      )..where((p) => p.id.equals(id))).getSingleOrNull();
      expect(masihAda, isNotNull);
    });

    test('barang dengan stok 0 berhasil dihapus', () async {
      final id = await buatProduk(stok: 0);
      await db.deleteProduct(id);
      final sudahHilang = await (db.select(
        db.products,
      )..where((p) => p.id.equals(id))).getSingleOrNull();
      expect(sudahHilang, isNull);
    });

    test('jasa boleh dihapus kapan saja', () async {
      final id = await buatProduk(
        nama: 'Jasa Fotokopi',
        jenis: JenisProduk.jasa,
        hargaJual: 500,
        stok: 0,
      );
      await db.deleteProduct(id);
      final sudahHilang = await (db.select(
        db.products,
      )..where((p) => p.id.equals(id))).getSingleOrNull();
      expect(sudahHilang, isNull);
    });

    test('riwayat tetap terbaca dengan namaSnapshot setelah produk dihapus',
        () async {
      final rotiId = await buatProduk(stok: 10);
      final purchaseId = await db.createPurchase(
        items: [
          PurchaseItemInput(productId: rotiId, jumlah: 10, hargaBeli: 3000),
        ],
        metode: 'tunai',
      );
      final productionId = await db.createProduction(
        productId: rotiId,
        jumlah: 5,
        kedaluwarsa: DateTime(2027, 2, 1),
      );
      final saleId = await db.createSale(
        items: [
          SaleItemInput(
            productId: rotiId,
            nama: 'Roti Coklat',
            harga: 5000,
            jumlah: 15,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 75000,
      );
      // Stok: 10 + 10 + 5 - 15 = 10. Jual habis lewat penyesuaian
      // stok supaya syarat hapus (stok 0) terpenuhi.
      await db.adjustStock(
        productId: rotiId,
        jumlah: 10,
        jenis: 'keluar',
        catatan: 'Habiskan stok untuk test hapus',
      );
      await db.deleteProduct(rotiId);

      final purchaseItems = await db.getPurchaseItems(purchaseId);
      expect(purchaseItems.single.namaSnapshot, 'Roti Coklat');

      final produksi = await (db.select(
        db.productions,
      )..where((p) => p.id.equals(productionId))).getSingle();
      expect(produksi.namaSnapshot, 'Roti Coklat');
      expect(produksi.kedaluwarsa, DateTime(2027, 2, 1));

      final saleItems = await db.getSaleItems(saleId);
      expect(saleItems.single.namaSnapshot, 'Roti Coklat');

      final movements = await db.select(db.stockMovements).get();
      expect(movements, isNotEmpty);
      expect(
        movements.map((m) => m.namaSnapshot).toSet(),
        {'Roti Coklat'},
      );
    });
  });

  group('payDebt nominal lebih besar dari sisa', () {
    test('tercatat sebesar sisa, status lunas, kas bergerak sebesar sisa',
        () async {
      await db.seedIfEmpty();
      await buatProduk(stok: 100);
      final roti = (await db.select(db.products).get()).single;
      final purchaseId = await db.createPurchase(
        items: [
          PurchaseItemInput(productId: roti.id, jumlah: 8, hargaBeli: 3000),
        ],
        metode: 'kredit',
      );
      final hutang = (await db.select(db.debts).get()).single;
      expect(hutang.total, 24000);
      expect(hutang.sisa, 24000);

      await db.payDebt(debtId: hutang.id, jumlah: 30000, metode: 'tunai');

      final sesudah = await (db.select(
        db.debts,
      )..where((d) => d.id.equals(hutang.id))).getSingle();
      expect(sesudah.sudahDibayar, 24000);
      expect(sesudah.sisa, 0);
      expect(sesudah.status, 'lunas');

      final payments = await db.getDebtPayments(hutang.id);
      expect(payments.length, 1);
      expect(payments.single.jumlah, 24000);

      // Kas bergerak sebesar sisa (24000), bukan nominal yang diketik.
      // Saldo kas boleh negatif: kas awal 0 - 24000.
      final kas = await (db.select(
        db.cashAccounts,
      )..where((a) => a.nama.equals('Kas'))).getSingle();
      expect(kas.saldo, -24000);
      final purchase = await (db.select(
        db.purchases,
      )..where((p) => p.id.equals(purchaseId))).getSingle();
      expect(purchase.statusBayar, 'lunas');
    });
  });

  group('createSale pelanggan telepon/alamat', () {
    test('pelanggan baru dibuat beserta telepon dan alamat', () async {
      final rotiId = await buatProduk(stok: 10);
      final saleId = await db.createSale(
        items: [
          SaleItemInput(
            productId: rotiId,
            nama: 'Roti Coklat',
            harga: 5000,
            jumlah: 1,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 5000,
        pelangganNama: 'Budi',
        pelangganTelepon: '0812-1111',
        pelangganAlamat: 'Jl. Merdeka 1',
      );
      final sale = await (db.select(
        db.sales,
      )..where((s) => s.id.equals(saleId))).getSingle();
      final pelanggan = await (db.select(
        db.customers,
      )..where((c) => c.id.equals(sale.pelangganId!))).getSingle();
      expect(pelanggan.nama, 'Budi');
      expect(pelanggan.telepon, '0812-1111');
      expect(pelanggan.alamat, 'Jl. Merdeka 1');
    });

    test('pelanggan lama yang ditemukan dari nama ikut di-update', () async {
      final pelangganId = await db.insertCustomer(nama: 'Budi');
      final rotiId = await buatProduk(stok: 10);
      await db.createSale(
        items: [
          SaleItemInput(
            productId: rotiId,
            nama: 'Roti Coklat',
            harga: 5000,
            jumlah: 1,
          ),
        ],
        diskon: 0,
        metode: 'tunai',
        uangDiterima: 5000,
        pelangganNama: 'Budi',
        pelangganTelepon: '0812-2222',
        pelangganAlamat: 'Jl. Sudirman 2',
      );
      final pelanggan = await (db.select(
        db.customers,
      )..where((c) => c.id.equals(pelangganId))).getSingle();
      expect(pelanggan.telepon, '0812-2222');
      expect(pelanggan.alamat, 'Jl. Sudirman 2');
      expect((await db.select(db.customers).get()).length, 1);
    });
  });
}
