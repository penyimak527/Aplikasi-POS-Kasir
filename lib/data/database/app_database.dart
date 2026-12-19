import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Jenis produk: barang dagangan, produk buatan sendiri, atau jasa.
class JenisProduk {
  static const String dagangan = 'dagangan';
  static const String produksi = 'produksi';
  static const String jasa = 'jasa';

  static String label(String jenis) {
    switch (jenis) {
      case dagangan:
        return 'Barang Dagangan';
      case produksi:
        return 'Produk Buatan Sendiri';
      case jasa:
        return 'Jasa';
      default:
        return jenis;
    }
  }
}

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
}

class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  TextColumn get kode => text().nullable()();
  IntColumn get kategoriId => integer().nullable().references(Categories, #id)();
  TextColumn get jenis => text().withDefault(const Constant(JenisProduk.dagangan))();
  TextColumn get satuan => text().withDefault(const Constant('Pcs'))();
  IntColumn get hargaModal => integer().withDefault(const Constant(0))();
  IntColumn get hargaJual => integer()();
  RealColumn get stok => real().withDefault(const Constant(0))();
  RealColumn get stokMinimum => real().withDefault(const Constant(0))();
  TextColumn get foto => text().nullable()();
  BoolColumn get aktif => boolean().withDefault(const Constant(true))();
  DateTimeColumn get dibuatPada => dateTime().withDefault(currentDateAndTime)();
}

class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  TextColumn get telepon => text().nullable()();
  TextColumn get alamat => text().nullable()();
  TextColumn get catatan => text().nullable()();
}

class Suppliers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  TextColumn get telepon => text().nullable()();
  TextColumn get alamat => text().nullable()();
  TextColumn get catatan => text().nullable()();
}

class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nomor => text().unique()();
  DateTimeColumn get tanggal => dateTime().withDefault(currentDateAndTime)();
  IntColumn get pelangganId => integer().nullable().references(Customers, #id)();
  IntColumn get subtotal => integer().withDefault(const Constant(0))();
  IntColumn get diskon => integer().withDefault(const Constant(0))();
  IntColumn get total => integer()();
  TextColumn get metode => text().withDefault(const Constant('tunai'))();
  IntColumn get uangDiterima => integer().nullable()();
  IntColumn get kembalian => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('selesai'))();
  IntColumn get kasirId => integer().nullable().references(Users, #id)();
}

class SaleItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().references(Sales, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  TextColumn get namaSnapshot => text()();
  IntColumn get hargaSnapshot => integer()();
  /// Snapshot harga modal produk saat penjualan terjadi (Tahap 6).
  /// Dipakai laporan Keuntungan supaya harga modal yang diedit
  /// belakangan tidak mengubah keuntungan penjualan lama.
  IntColumn get hargaModal => integer().withDefault(const Constant(0))();
  RealColumn get jumlah => real()();
  IntColumn get subtotal => integer()();
}

class Purchases extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nomor => text().unique()();
  IntColumn get supplierId => integer().nullable().references(Suppliers, #id)();
  DateTimeColumn get tanggal => dateTime().withDefault(currentDateAndTime)();
  IntColumn get total => integer()();
  TextColumn get metode => text().withDefault(const Constant('tunai'))();
  TextColumn get statusBayar => text().withDefault(const Constant('lunas'))();
  TextColumn get statusTerima => text().withDefault(const Constant('diterima'))();
}

class PurchaseItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get purchaseId => integer().references(Purchases, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  TextColumn get namaSnapshot => text()();
  RealColumn get jumlah => real()();
  IntColumn get hargaBeli => integer()();
  IntColumn get subtotal => integer()();
}

class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get namaSnapshot => text()();
  TextColumn get jenis => text()();
  RealColumn get jumlah => real()();
  RealColumn get stokSebelum => real()();
  RealColumn get stokSesudah => real()();
  TextColumn get referensiId => text().nullable()();
  DateTimeColumn get tanggal => dateTime().withDefault(currentDateAndTime)();
  TextColumn get catatan => text().nullable()();
}

class Productions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nomor => text().unique()();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get namaSnapshot => text()();
  RealColumn get jumlah => real()();
  DateTimeColumn get tanggal => dateTime().withDefault(currentDateAndTime)();
  IntColumn get totalBiaya => integer().nullable()();
  IntColumn get hargaModalHasil => integer().nullable()();
  DateTimeColumn get kedaluwarsa => dateTime().nullable()();
}

class Returns extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().references(Sales, #id)();
  DateTimeColumn get tanggal => dateTime().withDefault(currentDateAndTime)();
  TextColumn get alasan => text().nullable()();
  TextColumn get kondisi => text().nullable()();
  IntColumn get total => integer().withDefault(const Constant(0))();
}

class ReturnItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get returnId => integer().references(Returns, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  TextColumn get namaSnapshot => text()();
  RealColumn get jumlah => real()();
  BoolColumn get layakJual => boolean().withDefault(const Constant(true))();
}

/// Retur pembelian ke supplier (sederhana): barang dikembalikan,
/// stok berkurang, dan hutang / kas disesuaikan.
class PurchaseReturns extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get purchaseId => integer().references(Purchases, #id)();
  DateTimeColumn get tanggal => dateTime().withDefault(currentDateAndTime)();
  TextColumn get alasan => text().nullable()();
  IntColumn get total => integer().withDefault(const Constant(0))();
}

class PurchaseReturnItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get purchaseReturnId =>
      integer().references(PurchaseReturns, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  TextColumn get namaSnapshot => text()();
  RealColumn get jumlah => real()();
}

class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tipe => text()();
  IntColumn get kontakId => integer().nullable()();
  IntColumn get saleId => integer().nullable().references(Sales, #id)();
  IntColumn get purchaseId => integer().nullable().references(Purchases, #id)();
  IntColumn get total => integer()();
  IntColumn get sudahDibayar => integer().withDefault(const Constant(0))();
  IntColumn get sisa => integer()();
  DateTimeColumn get jatuhTempo => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('belum_lunas'))();
}

class DebtPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get debtId => integer().references(Debts, #id)();
  DateTimeColumn get tanggal => dateTime().withDefault(currentDateAndTime)();
  IntColumn get jumlah => integer()();
  TextColumn get metode => text().nullable()();
  TextColumn get catatan => text().nullable()();
}

class CashAccounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  IntColumn get saldo => integer().withDefault(const Constant(0))();
}

class CashMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get akunId => integer().references(CashAccounts, #id)();
  TextColumn get tipe => text()();
  TextColumn get kategori => text().nullable()();
  IntColumn get jumlah => integer()();
  TextColumn get referensi => text().nullable()();
  DateTimeColumn get tanggal => dateTime().withDefault(currentDateAndTime)();
  TextColumn get catatan => text().nullable()();
}

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  TextColumn get peran => text().withDefault(const Constant('kasir'))();
  TextColumn get pin => text().nullable()();
}

/// Rekening toko untuk pembayaran Transfer (fitur pembayaran v1).
/// Bisa lebih dari satu; yang aktif tampil sebagai pilihan di Kasir.
/// Gambar QRIS tidak disimpan di sini — path-nya ada di `settings`
/// dengan kunci `qris_gambar`.
class Rekening extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get bank => text()();
  TextColumn get nomor => text()();
  TextColumn get atasNama => text().nullable()();
  BoolColumn get aktif => boolean().withDefault(const Constant(true))();
  DateTimeColumn get dibuatPada => dateTime().withDefault(currentDateAndTime)();
}

class Settings extends Table {
  TextColumn get kunci => text()();
  TextColumn get nilai => text().nullable()();

  @override
  Set<Column> get primaryKey => {kunci};
}

/// Satu baris pembelian: produk, jumlah, dan harga beli per satuan.
class PurchaseItemInput {
  const PurchaseItemInput({
    required this.productId,
    required this.jumlah,
    required this.hargaBeli,
  });

  final int? productId;
  final double jumlah;
  final int hargaBeli;
}

/// Satu baris retur penjualan: produk, jumlah, dan kondisi barang.
/// [layakJual] true = kembali ke stok; false = rusak, tidak kembali.
class ReturnItemInput {
  const ReturnItemInput({
    required this.productId,
    required this.jumlah,
    this.layakJual = true,
  });

  final int? productId;
  final double jumlah;
  final bool layakJual;
}

/// Satu baris retur pembelian: produk dan jumlah yang dikembalikan.
class PurchaseReturnItemInput {
  const PurchaseReturnItemInput({
    required this.productId,
    required this.jumlah,
  });

  final int? productId;
  final double jumlah;
}
class SaleItemInput {
  const SaleItemInput({
    required this.productId,
    required this.nama,
    required this.harga,
    required this.jumlah,
  });

  final int? productId;
  final String nama;
  final int harga;
  final double jumlah;
}

@DriftDatabase(
  tables: [
    Categories,
    Products,
    Customers,
    Suppliers,
    Sales,
    SaleItems,
    Purchases,
    PurchaseItems,
    StockMovements,
    Productions,
    Returns,
    ReturnItems,
    PurchaseReturns,
    PurchaseReturnItems,
    Debts,
    DebtPayments,
    CashAccounts,
    CashMovements,
    Users,
    Rekening,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 5;

  /// Migrasi: v2 menambah tabel retur pembelian; v3 menambah kolom
  /// snapshot harga modal di `sale_items` (Tahap 6, laporan
  /// Keuntungan); v4 menambah tabel `rekening` untuk pembayaran
  /// Transfer (fitur pembayaran v1); v5 menambah kolom
  /// `nama_snapshot` di `purchase_items`, `return_items`,
  /// `purchase_return_items`, `productions`, dan `stock_movements`
  /// (supaya riwayat tetap terbaca setelah produk dihapus) serta
  /// kolom `kedaluwarsa` di `productions`. Instalasi baru membuat
  /// semua tabel lewat onCreate.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async => await m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(purchaseReturns);
        await m.createTable(purchaseReturnItems);
      }
      if (from < 3) {
        await m.addColumn(saleItems, saleItems.hargaModal);
      }
      if (from < 4) {
        await m.createTable(rekening);
      }
      if (from < 5) {
        // Kolom nama_snapshot ditambah lewat SQL mentah dengan
        // DEFAULT supaya ALTER TABLE tidak gagal pada tabel yang
        // sudah berisi baris (SQLite menolak menambah kolom NOT
        // NULL tanpa nilai default).
        const tabelSnapshot = [
          'purchase_items',
          'return_items',
          'purchase_return_items',
          'productions',
          'stock_movements',
        ];
        for (final tabel in tabelSnapshot) {
          await customStatement(
            'ALTER TABLE $tabel ADD COLUMN nama_snapshot TEXT NOT NULL '
            "DEFAULT 'Produk dihapus'",
          );
        }
        await m.addColumn(productions, productions.kedaluwarsa);
        // Backfill: isi nama_snapshot dari nama produk yang masih
        // ada; baris yang produknya sudah tidak ada (atau tanpa
        // produk) mendapat 'Produk dihapus'.
        for (final tabel in tabelSnapshot) {
          await customStatement(
            'UPDATE $tabel SET nama_snapshot = COALESCE('
            '(SELECT nama FROM products '
            'WHERE products.id = $tabel.product_id), '
            "'Produk dihapus')",
          );
        }
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'pos_kasir');
  }

  /// Mengamati semua produk aktif, diurutkan berdasarkan nama.
  Stream<List<Product>> watchProducts() {
    return (select(products)
          ..where((p) => p.aktif.equals(true))
          ..orderBy([(p) => OrderingTerm(expression: p.nama)]))
        .watch();
  }

  /// Produk dengan stok di bawah atau sama dengan stok minimum.
  Stream<List<Product>> watchLowStockProducts() {
    return (select(products)
          ..where((p) => p.aktif.equals(true))
          ..where((p) => p.stok.isSmallerOrEqual(p.stokMinimum))
          ..orderBy([(p) => OrderingTerm(expression: p.nama)]))
        .watch();
  }

  Future<String?> getSetting(String kunci) async {
    final row = await (select(settings)..where((s) => s.kunci.equals(kunci)))
        .getSingleOrNull();
    return row?.nilai;
  }

  Future<void> upsertSetting(String kunci, String nilai) async {
    await into(settings).insertOnConflictUpdate(
      SettingsCompanion.insert(kunci: kunci, nilai: Value(nilai)),
    );
  }

  /// Hapus satu kunci pengaturan (dipakai untuk menghapus gambar QRIS).
  Future<void> deleteSetting(String kunci) async {
    await (delete(settings)..where((s) => s.kunci.equals(kunci))).go();
  }

  /// Semua rekening, diurutkan berdasarkan nama bank.
  Stream<List<RekeningData>> watchRekening() {
    return (select(rekening)
          ..orderBy([(r) => OrderingTerm(expression: r.bank)]))
        .watch();
  }

  /// Rekening aktif saja, untuk pilihan di Kasir.
  Future<List<RekeningData>> getRekeningAktif() async {
    return (select(rekening)
          ..where((r) => r.aktif.equals(true))
          ..orderBy([(r) => OrderingTerm(expression: r.bank)]))
        .get();
  }

  Future<int> insertRekening(RekeningCompanion data) {
    return into(rekening).insert(data);
  }

  Future<void> updateRekening(int id, RekeningCompanion data) async {
    await (update(rekening)..where((r) => r.id.equals(id))).write(data);
  }

  Future<void> deleteRekening(int id) async {
    await (delete(rekening)..where((r) => r.id.equals(id))).go();
  }

  /// Semua kategori, diurutkan berdasarkan nama.
  Stream<List<Category>> watchCategories() {
    return (select(categories)
          ..orderBy([(c) => OrderingTerm(expression: c.nama)]))
        .watch();
  }

  /// Semua penjualan, terbaru dulu (termasuk yang batal).
  Stream<List<Sale>> watchSales() {
    return (select(sales)
          ..orderBy([(s) => OrderingTerm(expression: s.tanggal, mode: OrderingMode.desc)]))
        .watch();
  }

  /// Item-item dari satu penjualan.
  Stream<List<SaleItem>> watchSaleItems(int saleId) {
    return (select(saleItems)
          ..where((i) => i.saleId.equals(saleId))
          ..orderBy([(i) => OrderingTerm(expression: i.id)]))
        .watch();
  }

  Future<List<SaleItem>> getSaleItems(int saleId) async {
    return (select(saleItems)..where((i) => i.saleId.equals(saleId))).get();
  }

  /// Satu penjualan beserta item-itemnya.
  Future<({Sale sale, List<SaleItem> items})> getSaleWithItems(
    int saleId,
  ) async {
    final sale = await (select(sales)
          ..where((s) => s.id.equals(saleId)))
        .getSingle();
    final items = await getSaleItems(saleId);
    return (sale: sale, items: items);
  }

  /// Cari produk aktif berdasarkan kode/barcode.
  Future<Product?> getProductByCode(String kode) async {
    return (select(products)
          ..where((p) => p.kode.equals(kode))
          ..where((p) => p.aktif.equals(true)))
        .getSingleOrNull();
  }

  /// Produk terlaris (dari penjualan berstatus selesai).
  Stream<List<({Product product, double terjual})>> watchTopSellingProducts({
    int limit = 3,
  }) {
    final query = customSelect(
      'SELECT p.id AS id, p.nama AS nama, p.kode AS kode, '
      'p.kategori_id AS kategori_id, p.jenis AS jenis, p.satuan AS satuan, '
      'p.harga_modal AS harga_modal, p.harga_jual AS harga_jual, '
      'p.stok AS stok, p.stok_minimum AS stok_minimum, p.foto AS foto, '
      'p.aktif AS aktif, p.dibuat_pada AS dibuat_pada, '
      'SUM(si.jumlah) AS terjual '
      'FROM sale_items si '
      'JOIN sales s ON s.id = si.sale_id '
      'JOIN products p ON p.id = si.product_id '
      "WHERE s.status = 'selesai' "
      'GROUP BY p.id ORDER BY terjual DESC LIMIT ?',
      variables: [Variable.withInt(limit)],
      readsFrom: {products, sales, saleItems},
    );
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => (
              product: products.map(row.data),
              terjual: row.read<double>('terjual'),
            ),
          )
          .toList(),
    );
  }

  /// Tambah produk baru. Mengembalikan id produk.
  Future<int> insertProduct(ProductsCompanion product) {
    return into(products).insert(product);
  }

  /// Ubah produk yang sudah ada.
  Future<void> updateProduct(int id, ProductsCompanion product) async {
    await (update(products)..where((p) => p.id.equals(id))).write(product);
  }

  /// Hapus produk.
  /// - Barang dagangan / produk buatan sendiri: hanya boleh dihapus
  ///   bila stoknya sudah 0 (stok > 0 ditolak supaya barang yang
  ///   masih ada tidak hilang diam-diam).
  /// - Jasa: boleh dihapus kapan saja (tidak memakai stok).
  /// Riwayat (penjualan, pembelian, produksi, retur, pergerakan
  /// stok) tetap utuh karena tiap baris riwayat menyimpan
  /// `namaSnapshot`. Foreign key tidak ditegakkan SQLite di sini
  /// (tidak ada `PRAGMA foreign_keys` di aplikasi), jadi hapus
  /// tidak gagal karena baris riwayat yang merujuk produk.
  Future<void> deleteProduct(int id) async {
    final product = await (select(
      products,
    )..where((p) => p.id.equals(id))).getSingle();
    if (product.jenis != JenisProduk.jasa && product.stok > 0) {
      throw StateError(
        'Stok produk masih ada (${product.stok} ${product.satuan}). '
        'Habiskan atau sesuaikan stok menjadi 0 dulu sebelum menghapus.',
      );
    }
    await (delete(products)..where((p) => p.id.equals(id))).go();
  }

  /// Nonaktifkan produk (tidak dihapus, supaya riwayat penjualan
  /// yang memakai produk ini tetap utuh).
  Future<void> deactivateProduct(int id) async {
    await (update(products)..where((p) => p.id.equals(id))).write(
      const ProductsCompanion(aktif: Value(false)),
    );
  }

  /// Simpan satu penjualan secara atomik: baris penjualan, item-item
  /// dengan snapshot nama + harga, pengurangan stok (kecuali jasa),
  /// riwayat stok, saldo kas (untuk tunai), dan piutang (untuk kredit).
  /// Mengembalikan id penjualan yang dibuat.
  Future<int> createSale({
    required List<SaleItemInput> items,
    required int diskon,
    required String metode,
    int? uangDiterima,
    int? pelangganId,
    String? pelangganNama,
    String? pelangganTelepon,
    String? pelangganAlamat,
  }) async {
    if (items.isEmpty) {
      throw StateError('Keranjang kosong.');
    }
    final subtotal = items.fold<int>(
      0,
      (total, item) => total + (item.harga * item.jumlah).round(),
    );
    if (diskon < 0 || diskon > subtotal) {
      throw StateError('Diskon tidak valid.');
    }
    final total = subtotal - diskon;
    // Fitur pembayaran v1: nominal diterima wajib untuk tunai,
    // transfer, dan QRIS, dan tidak boleh kurang dari total.
    // Kredit: uangDiterima berarti uang muka (boleh 0 / null),
    // tapi tidak boleh lebih dari total.
    if (metode == 'tunai' ||
        metode == 'transfer' ||
        metode == 'qris') {
      if (uangDiterima == null || uangDiterima < total) {
        throw StateError('Uang diterima kurang dari total.');
      }
    } else if (metode == 'kredit') {
      if (uangDiterima != null && uangDiterima < 0) {
        throw StateError('Uang muka tidak boleh negatif.');
      }
      if (uangDiterima != null && uangDiterima > total) {
        throw StateError('Uang muka tidak boleh lebih dari total.');
      }
    }

    return transaction(() async {
      // Pelanggan opsional: cari berdasarkan nama, buat baru bila belum ada.
      // Telepon/alamat yang diberikan ikut disimpan: pada pelanggan
      // baru saat insert, pada pelanggan lama lewat update (hanya
      // field yang diisi yang diubah).
      var pelangganIdFinal = pelangganId;
      final namaPelanggan = pelangganNama?.trim();
      final teleponPelanggan = pelangganTelepon?.trim();
      final alamatPelanggan = pelangganAlamat?.trim();
      if (pelangganIdFinal == null &&
          namaPelanggan != null &&
          namaPelanggan.isNotEmpty) {
        final existing = await (select(customers)
              ..where((c) => c.nama.equals(namaPelanggan)))
            .getSingleOrNull();
        if (existing != null) {
          if ((teleponPelanggan != null && teleponPelanggan.isNotEmpty) ||
              (alamatPelanggan != null && alamatPelanggan.isNotEmpty)) {
            await (update(customers)
                  ..where((c) => c.id.equals(existing.id)))
                .write(
                  CustomersCompanion(
                    telepon:
                        teleponPelanggan != null &&
                            teleponPelanggan.isNotEmpty
                        ? Value(teleponPelanggan)
                        : const Value.absent(),
                    alamat:
                        alamatPelanggan != null && alamatPelanggan.isNotEmpty
                        ? Value(alamatPelanggan)
                        : const Value.absent(),
                  ),
                );
          }
          pelangganIdFinal = existing.id;
        } else {
          pelangganIdFinal = await into(customers).insert(
            CustomersCompanion.insert(
              nama: namaPelanggan,
              telepon: Value(
                teleponPelanggan?.isEmpty == true ? null : teleponPelanggan,
              ),
              alamat: Value(
                alamatPelanggan?.isEmpty == true ? null : alamatPelanggan,
              ),
            ),
          );
        }
      }

      // Nomor nota: TRX-YYMMDD-XXXX (urut harian).
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final todayCount =
          await (select(sales)
                ..where((s) => s.tanggal.isBiggerOrEqualValue(startOfDay)))
              .get()
              .then((rows) => rows.length);
      final nomor =
          'TRX-${now.year % 100}${now.month.toString().padLeft(2, '0')}'
          '${now.day.toString().padLeft(2, '0')}-'
          '${(todayCount + 1).toString().padLeft(4, '0')}';

      final saleId = await into(sales).insert(
        SalesCompanion.insert(
          nomor: nomor,
          tanggal: Value(now),
          pelangganId: Value(pelangganIdFinal),
          subtotal: Value(subtotal),
          diskon: Value(diskon),
          total: total,
          metode: Value(metode),
          uangDiterima: Value(uangDiterima),
          kembalian: Value(
            metode == 'tunai' && uangDiterima != null
                ? uangDiterima - total
                : null,
          ),
          status: const Value('selesai'),
        ),
      );

      for (final item in items) {
        // Snapshot harga modal produk saat penjualan (Tahap 6):
        // dipakai laporan Keuntungan; 0 bila tanpa produk / jasa.
        var hargaModal = 0;
        Product? product;
        if (item.productId != null) {
          product = await (select(products)
                ..where((p) => p.id.equals(item.productId!)))
              .getSingle();
          hargaModal = product.hargaModal;
        }
        await into(saleItems).insert(
          SaleItemsCompanion.insert(
            saleId: saleId,
            productId: Value(item.productId),
            namaSnapshot: item.nama,
            hargaSnapshot: item.harga,
            hargaModal: Value(hargaModal),
            jumlah: item.jumlah,
            subtotal: (item.harga * item.jumlah).round(),
          ),
        );

        // Jasa tidak memakai stok.
        if (item.productId == null) continue;
        final produk = product!;
        if (produk.jenis == JenisProduk.jasa) continue;
        if (produk.stok < item.jumlah) {
          throw StateError('Stok ${produk.nama} tidak mencukupi.');
        }
        final stokSesudah = produk.stok - item.jumlah;
        await (update(products)
              ..where((p) => p.id.equals(produk.id)))
            .write(ProductsCompanion(stok: Value(stokSesudah)));
        await into(stockMovements).insert(
          StockMovementsCompanion.insert(
            productId: produk.id,
            namaSnapshot: produk.nama,
            jenis: 'penjualan',
            jumlah: item.jumlah,
            stokSebelum: produk.stok,
            stokSesudah: stokSesudah,
            referensiId: Value(nomor),
            tanggal: Value(now),
            catatan: Value('Penjualan $nomor'),
          ),
        );
      }

      // Tunai: saldo kas bertambah.
      if (metode == 'tunai') {
        final kas = await (select(cashAccounts)
              ..where((a) => a.nama.equals('Kas')))
            .getSingleOrNull();
        final akun =
            kas ??
            (await select(cashAccounts).get()).firstOrNull;
        if (akun != null) {
          await (update(cashAccounts)
                ..where((a) => a.id.equals(akun.id)))
              .write(CashAccountsCompanion(saldo: Value(akun.saldo + total)));
          await into(cashMovements).insert(
            CashMovementsCompanion.insert(
              akunId: akun.id,
              tipe: 'masuk',
              kategori: const Value('penjualan'),
              jumlah: total,
              referensi: Value(nomor),
              tanggal: Value(now),
              catatan: Value('Penjualan $nomor'),
            ),
          );
        }
      }

      // Kredit: dicatat sebagai piutang pelanggan. Uang muka
      // (uangDiterima, bila ada) mengurangi sisa piutang; kalau
      // uang muka menutupi seluruh total, piutang langsung lunas.
      if (metode == 'kredit') {
        final uangMuka = uangDiterima ?? 0;
        final sisa = total - uangMuka;
        await into(debts).insert(
          DebtsCompanion.insert(
            tipe: 'piutang',
            kontakId: Value(pelangganIdFinal),
            saleId: Value(saleId),
            total: total,
            sudahDibayar: Value(uangMuka),
            sisa: sisa,
            status: Value(sisa <= 0 ? 'lunas' : 'belum_lunas'),
          ),
        );
      }

      return saleId;
    });
  }

  /// Batalkan penjualan yang sudah selesai: status menjadi batal,
  /// stok dikembalikan (kecuali jasa), saldo kas dikurangi bila tunai,
  /// dan piutang ditandai batal bila kredit. Semua tercatat di
  /// riwayat stok / riwayat kas.
  Future<void> cancelSale(int saleId) async {
    return transaction(() async {
      final sale = await (select(sales)
            ..where((s) => s.id.equals(saleId)))
          .getSingle();
      if (sale.status != 'selesai') {
        throw StateError('Hanya penjualan selesai yang bisa dibatalkan.');
      }
      final now = DateTime.now();
      final items = await getSaleItems(saleId);

      for (final item in items) {
        if (item.productId == null) continue;
        final product = await (select(products)
              ..where((p) => p.id.equals(item.productId!)))
            .getSingle();
        if (product.jenis == JenisProduk.jasa) continue;
        final stokSesudah = product.stok + item.jumlah;
        await (update(products)
              ..where((p) => p.id.equals(product.id)))
            .write(ProductsCompanion(stok: Value(stokSesudah)));
        await into(stockMovements).insert(
          StockMovementsCompanion.insert(
            productId: product.id,
            namaSnapshot: product.nama,
            jenis: 'pembatalan',
            jumlah: item.jumlah,
            stokSebelum: product.stok,
            stokSesudah: stokSesudah,
            referensiId: Value(sale.nomor),
            tanggal: Value(now),
            catatan: Value('Pembatalan ${sale.nomor}'),
          ),
        );
      }

      if (sale.metode == 'tunai') {
        final kas = await (select(cashAccounts)
              ..where((a) => a.nama.equals('Kas')))
            .getSingleOrNull();
        final akun =
            kas ?? (await select(cashAccounts).get()).firstOrNull;
        if (akun != null) {
          await (update(cashAccounts)
                ..where((a) => a.id.equals(akun.id)))
              .write(
                CashAccountsCompanion(saldo: Value(akun.saldo - sale.total)),
              );
          await into(cashMovements).insert(
            CashMovementsCompanion.insert(
              akunId: akun.id,
              tipe: 'keluar',
              kategori: const Value('pembatalan_penjualan'),
              jumlah: sale.total,
              referensi: Value(sale.nomor),
              tanggal: Value(now),
              catatan: Value('Pembatalan ${sale.nomor}'),
            ),
          );
        }
      }

      if (sale.metode == 'kredit') {
        await (update(debts)..where((d) => d.saleId.equals(saleId))).write(
          const DebtsCompanion(status: Value('batal')),
        );
      }

      await (update(sales)..where((s) => s.id.equals(saleId))).write(
        const SalesCompanion(status: Value('batal')),
      );
    });
  }

  // ------------------------------------------------------------------
  // Tahap 4 — Stok, Pembelian, Produksi, Retur
  // ------------------------------------------------------------------

  /// Semua supplier, diurutkan berdasarkan nama.
  Stream<List<Supplier>> watchSuppliers() {
    return (select(suppliers)
          ..orderBy([(s) => OrderingTerm(expression: s.nama)]))
        .watch();
  }

  /// Tambah supplier baru (dipakai juga dari form pembelian bila
  /// supplier belum ada). Mengembalikan id supplier.
  Future<int> insertSupplier({
    required String nama,
    String? telepon,
    String? alamat,
    String? catatan,
  }) {
    return into(suppliers).insert(
      SuppliersCompanion.insert(
        nama: nama,
        telepon: Value(telepon),
        alamat: Value(alamat),
        catatan: Value(catatan),
      ),
    );
  }

  /// Semua pergerakan stok, terbaru dulu.
  Stream<List<StockMovement>> watchStockMovements() {
    return (select(stockMovements)
          ..orderBy([
            (m) => OrderingTerm(expression: m.tanggal, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Semua pembelian, terbaru dulu.
  Stream<List<Purchase>> watchPurchases() {
    return (select(purchases)
          ..orderBy([
            (p) => OrderingTerm(expression: p.tanggal, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Semua produksi, terbaru dulu.
  Stream<List<Production>> watchProductions() {
    return (select(productions)
          ..orderBy([
            (p) => OrderingTerm(expression: p.tanggal, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Semua retur penjualan, terbaru dulu.
  Stream<List<Return>> watchReturns() {
    return (select(returns)
          ..orderBy([
            (r) => OrderingTerm(expression: r.tanggal, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Item-item dari satu pembelian.
  Future<List<PurchaseItem>> getPurchaseItems(int purchaseId) async {
    return (select(
      purchaseItems,
    )..where((i) => i.purchaseId.equals(purchaseId))).get();
  }

  /// Satu pembelian beserta item-itemnya.
  Future<({Purchase purchase, List<PurchaseItem> items})>
  getPurchaseWithItems(int purchaseId) async {
    final purchase = await (select(
      purchases,
    )..where((p) => p.id.equals(purchaseId))).getSingle();
    final items = await getPurchaseItems(purchaseId);
    return (purchase: purchase, items: items);
  }

  /// Retur-retur dari satu penjualan (untuk detail penjualan).
  Future<List<Return>> getReturnsForSale(int saleId) async {
    return (select(returns)
          ..where((r) => r.saleId.equals(saleId))
          ..orderBy([
            (r) => OrderingTerm(expression: r.tanggal, mode: OrderingMode.desc),
          ]))
        .get();
  }

  /// Item-item dari satu retur penjualan.
  Future<List<ReturnItem>> getReturnItems(int returnId) async {
    return (select(
      returnItems,
    )..where((i) => i.returnId.equals(returnId))).get();
  }

  /// Retur-retur pembelian dari satu pembelian (untuk detail pembelian).
  Future<List<PurchaseReturn>> getPurchaseReturns(int purchaseId) async {
    return (select(purchaseReturns)
          ..where((r) => r.purchaseId.equals(purchaseId))
          ..orderBy([
            (r) => OrderingTerm(expression: r.tanggal, mode: OrderingMode.desc),
          ]))
        .get();
  }

  /// Item-item dari satu retur pembelian.
  Future<List<PurchaseReturnItem>> getPurchaseReturnItems(
    int purchaseReturnId,
  ) async {
    return (select(
      purchaseReturnItems,
    )..where((i) => i.purchaseReturnId.equals(purchaseReturnId))).get();
  }

  /// Sisa jumlah tiap produk yang masih bisa diretur dari satu
  /// penjualan: jumlah terjual dikurangi retur-retur sebelumnya.
  Future<Map<int, double>> getReturnableQuantities(int saleId) async {
    final items = await getSaleItems(saleId);
    final hasil = <int, double>{};
    for (final item in items) {
      if (item.productId != null) {
        hasil[item.productId!] = item.jumlah;
      }
    }
    final returs = await getReturnsForSale(saleId);
    for (final retur in returs) {
      for (final ri in await getReturnItems(retur.id)) {
        if (ri.productId != null && hasil.containsKey(ri.productId)) {
          hasil[ri.productId!] = hasil[ri.productId!]! - ri.jumlah;
        }
      }
    }
    return hasil;
  }

  /// Sisa jumlah tiap produk yang masih bisa diretur dari satu
  /// pembelian: jumlah dibeli dikurangi retur pembelian sebelumnya.
  Future<Map<int, double>> getReturnablePurchaseQuantities(
    int purchaseId,
  ) async {
    final items = await getPurchaseItems(purchaseId);
    final hasil = <int, double>{};
    for (final item in items) {
      if (item.productId != null) {
        hasil[item.productId!] = item.jumlah;
      }
    }
    final returs = await getPurchaseReturns(purchaseId);
    for (final retur in returs) {
      for (final ri in await getPurchaseReturnItems(retur.id)) {
        if (ri.productId != null && hasil.containsKey(ri.productId)) {
          hasil[ri.productId!] = hasil[ri.productId!]! - ri.jumlah;
        }
      }
    }
    return hasil;
  }

  /// Akun kas utama (nama "Kas"), atau akun pertama bila belum ada.
  Future<CashAccount?> _ambilAkunKas() async {
    return await (select(
              cashAccounts,
            )..where((a) => a.nama.equals('Kas')))
            .getSingleOrNull() ??
        (await select(cashAccounts).get()).firstOrNull;
  }

  /// Sesuaikan saldo satu akun kas: [delta] positif = uang masuk,
  /// negatif = uang keluar. Mencatat riwayat kas. Bila [akunId]
  /// diisi, akun itu yang dipakai; bila tidak, akun "Kas".
  /// Saldo BOLEH menjadi negatif (diputuskan di Tahap 5, lihat
  /// README): aplikasi hanya memperingatkan di UI, tidak menolak.
  Future<void> _sesuaikanKas({
    required int delta,
    required String kategori,
    required String referensi,
    required DateTime tanggal,
    int? akunId,
    String? catatan,
  }) async {
    if (delta == 0) return;
    final akun = akunId == null
        ? await _ambilAkunKas()
        : await (select(cashAccounts)..where((a) => a.id.equals(akunId)))
            .getSingleOrNull();
    if (akun == null) return;
    await (update(cashAccounts)..where((a) => a.id.equals(akun.id))).write(
      CashAccountsCompanion(saldo: Value(akun.saldo + delta)),
    );
    await into(cashMovements).insert(
      CashMovementsCompanion.insert(
        akunId: akun.id,
        tipe: delta > 0 ? 'masuk' : 'keluar',
        kategori: Value(kategori),
        jumlah: delta.abs(),
        referensi: Value(referensi),
        tanggal: Value(tanggal),
        catatan: Value(catatan ?? referensi),
      ),
    );
  }

  /// Ubah stok satu produk sebesar [delta] (positif = bertambah,
  /// negatif = berkurang) dan catat di `stock_movements`.
  /// Dipakai di dalam transaction oleh pembelian, produksi, dan retur.
  /// Mengembalikan stok sesudah perubahan.
  Future<double> _ubahStok({
    required int productId,
    required double delta,
    required String jenis,
    required String referensi,
    required DateTime tanggal,
    String? catatan,
  }) async {
    final product = await (select(
      products,
    )..where((p) => p.id.equals(productId))).getSingle();
    if (product.jenis == JenisProduk.jasa) {
      throw StateError('Jasa tidak memakai stok.');
    }
    final stokSesudah = product.stok + delta;
    if (stokSesudah < 0) {
      throw StateError('Stok ${product.nama} tidak mencukupi.');
    }
    await (update(products)..where((p) => p.id.equals(product.id))).write(
      ProductsCompanion(stok: Value(stokSesudah)),
    );
    await into(stockMovements).insert(
      StockMovementsCompanion.insert(
        productId: product.id,
        namaSnapshot: product.nama,
        jenis: jenis,
        jumlah: delta,
        stokSebelum: product.stok,
        stokSesudah: stokSesudah,
        referensiId: Value(referensi),
        tanggal: Value(tanggal),
        catatan: Value(catatan),
      ),
    );
    return stokSesudah;
  }

  /// Penyesuaian / stok masuk / stok keluar manual, atomik.
  /// - 'masuk': [jumlah] ditambahkan ke stok.
  /// - 'keluar': [jumlah] dikurangi dari stok (harus mencukupi).
  /// - 'penyesuaian': stok diatur menjadi [jumlah] (stok baru absolut).
  /// Jasa ditolak karena tidak memakai stok.
  Future<double> adjustStock({
    required int productId,
    required double jumlah,
    required String jenis,
    String? catatan,
  }) async {
    if (jenis != 'masuk' && jenis != 'keluar' && jenis != 'penyesuaian') {
      throw StateError('Jenis penyesuaian stok tidak dikenal: $jenis.');
    }
    if (jenis == 'penyesuaian' && jumlah < 0) {
      throw StateError('Stok baru tidak boleh negatif.');
    }
    if (jenis != 'penyesuaian' && jumlah <= 0) {
      throw StateError('Jumlah harus lebih dari 0.');
    }
    return transaction(() async {
      final product = await (select(
        products,
      )..where((p) => p.id.equals(productId))).getSingle();
      if (product.jenis == JenisProduk.jasa) {
        throw StateError('Jasa tidak memakai stok.');
      }
      final now = DateTime.now();
      final delta = switch (jenis) {
        'masuk' => jumlah,
        'keluar' => -jumlah,
        _ => jumlah - product.stok,
      };
      if (delta == 0) return product.stok;
      final jenisGerakan = jenis == 'penyesuaian' ? 'penyesuaian' : jenis;
      final label = switch (jenis) {
        'masuk' => 'Stok masuk',
        'keluar' => 'Stok keluar',
        _ => 'Penyesuaian stok',
      };
      return _ubahStok(
        productId: productId,
        delta: delta,
        jenis: jenisGerakan,
        referensi: 'STOK',
        tanggal: now,
        catatan: catatan == null || catatan.isEmpty
            ? label
            : '$label: $catatan',
      );
    });
  }

  /// Simpan satu pembelian secara atomik: baris pembelian + item,
  /// stok bertambah + riwayat stok, harga modal produk diperbarui
  /// ke harga beli terakhir, kas berkurang bila tunai, dan hutang
  /// supplier bila kredit. Mengembalikan id pembelian.
  Future<int> createPurchase({
    required List<PurchaseItemInput> items,
    required String metode,
    int? supplierId,
    String? supplierNama,
    DateTime? tanggal,
  }) async {
    if (items.isEmpty) {
      throw StateError('Pembelian kosong: tambahkan minimal satu produk.');
    }
    if (metode != 'tunai' && metode != 'kredit') {
      throw StateError('Metode pembelian harus Tunai atau Kredit.');
    }
    for (final item in items) {
      if (item.jumlah <= 0) {
        throw StateError('Jumlah produk harus lebih dari 0.');
      }
      if (item.hargaBeli < 0) {
        throw StateError('Harga beli tidak boleh negatif.');
      }
    }
    final total = items.fold<int>(
      0,
      (sum, item) => sum + (item.hargaBeli * item.jumlah).round(),
    );

    return transaction(() async {
      // Supplier opsional: cari berdasarkan nama, buat baru bila belum ada.
      var supplierIdFinal = supplierId;
      final namaSupplier = supplierNama?.trim();
      if (supplierIdFinal == null &&
          namaSupplier != null &&
          namaSupplier.isNotEmpty) {
        final existing = await (select(suppliers)
              ..where((s) => s.nama.equals(namaSupplier)))
            .getSingleOrNull();
        supplierIdFinal =
            existing?.id ??
            await into(suppliers).insert(
              SuppliersCompanion.insert(nama: namaSupplier),
            );
      }

      // Nomor pembelian: BLJ-YYMMDD-XXXX (urut harian).
      final now = tanggal ?? DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final todayCount =
          await (select(purchases)
                ..where((p) => p.tanggal.isBiggerOrEqualValue(startOfDay)))
              .get()
              .then((rows) => rows.length);
      final nomor =
          'BLJ-${now.year % 100}${now.month.toString().padLeft(2, '0')}'
          '${now.day.toString().padLeft(2, '0')}-'
          '${(todayCount + 1).toString().padLeft(4, '0')}';

      final purchaseId = await into(purchases).insert(
        PurchasesCompanion.insert(
          nomor: nomor,
          supplierId: Value(supplierIdFinal),
          tanggal: Value(now),
          total: total,
          metode: Value(metode),
          statusBayar: Value(metode == 'kredit' ? 'belum_lunas' : 'lunas'),
          statusTerima: const Value('diterima'),
        ),
      );

      for (final item in items) {
        final product = item.productId == null
            ? null
            : await (select(products)
                  ..where((p) => p.id.equals(item.productId!)))
                .getSingle();
        await into(purchaseItems).insert(
          PurchaseItemsCompanion.insert(
            purchaseId: purchaseId,
            productId: Value(item.productId),
            namaSnapshot: product?.nama ?? 'Produk dihapus',
            jumlah: item.jumlah,
            hargaBeli: item.hargaBeli,
            subtotal: (item.hargaBeli * item.jumlah).round(),
          ),
        );
        if (item.productId == null) continue;
        if (product!.jenis == JenisProduk.jasa) continue;
        await _ubahStok(
          productId: product.id,
          delta: item.jumlah,
          jenis: 'pembelian',
          referensi: nomor,
          tanggal: now,
          catatan: 'Pembelian $nomor',
        );
        // Harga modal mengikuti harga beli terakhir.
        await (update(products)..where((p) => p.id.equals(product.id))).write(
          ProductsCompanion(hargaModal: Value(item.hargaBeli)),
        );
      }

      if (metode == 'tunai') {
        await _sesuaikanKas(
          delta: -total,
          kategori: 'pembelian',
          referensi: nomor,
          tanggal: now,
          catatan: 'Pembelian $nomor',
        );
      } else {
        await into(debts).insert(
          DebtsCompanion.insert(
            tipe: 'hutang',
            kontakId: Value(supplierIdFinal),
            purchaseId: Value(purchaseId),
            total: total,
            sisa: total,
            status: const Value('belum_lunas'),
          ),
        );
      }

      return purchaseId;
    });
  }

  /// Simpan satu produksi sederhana secara atomik: baris produksi,
  /// stok produk jadi bertambah + riwayat stok, dan harga modal
  /// produk diperbarui bila total biaya diisi
  /// (harga modal = total biaya / jumlah). Bahan baku TIDAK
  /// dikurangi di tahap ini. [kedaluwarsa] dicatat di riwayat
  /// produksi saja (tidak ada peringatan kedaluwarsa).
  /// Mengembalikan id produksi.
  Future<int> createProduction({
    required int productId,
    required double jumlah,
    DateTime? tanggal,
    int? totalBiaya,
    DateTime? kedaluwarsa,
  }) async {
    if (jumlah <= 0) {
      throw StateError('Jumlah produksi harus lebih dari 0.');
    }
    if (totalBiaya != null && totalBiaya < 0) {
      throw StateError('Total biaya tidak boleh negatif.');
    }
    return transaction(() async {
      final product = await (select(
        products,
      )..where((p) => p.id.equals(productId))).getSingle();
      if (product.jenis != JenisProduk.produksi) {
        throw StateError(
          'Produksi hanya untuk Produk Buatan Sendiri.',
        );
      }
      final now = tanggal ?? DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final todayCount =
          await (select(productions)
                ..where((p) => p.tanggal.isBiggerOrEqualValue(startOfDay)))
              .get()
              .then((rows) => rows.length);
      final nomor =
          'PRD-${now.year % 100}${now.month.toString().padLeft(2, '0')}'
          '${now.day.toString().padLeft(2, '0')}-'
          '${(todayCount + 1).toString().padLeft(4, '0')}';
      final hargaModalHasil = totalBiaya == null
          ? null
          : (totalBiaya / jumlah).round();

      final productionId = await into(productions).insert(
        ProductionsCompanion.insert(
          nomor: nomor,
          productId: productId,
          namaSnapshot: product.nama,
          jumlah: jumlah,
          tanggal: Value(now),
          totalBiaya: Value(totalBiaya),
          hargaModalHasil: Value(hargaModalHasil),
          kedaluwarsa: Value(kedaluwarsa),
        ),
      );

      await _ubahStok(
        productId: productId,
        delta: jumlah,
        jenis: 'produksi',
        referensi: nomor,
        tanggal: now,
        catatan: 'Produksi $nomor',
      );
      if (hargaModalHasil != null) {
        await (update(products)..where((p) => p.id.equals(productId))).write(
          ProductsCompanion(hargaModal: Value(hargaModalHasil)),
        );
      }
      return productionId;
    });
  }

  /// Simpan satu retur penjualan secara atomik: baris retur +
  /// item, stok kembali untuk barang layak jual (barang rusak tidak
  /// kembali ke stok), dan penyesuaian uang: kas berkurang bila
  /// penjualan tunai, piutang berkurang bila penjualan kredit.
  /// Jumlah retur tidak boleh melebihi jumlah yang masih bisa
  /// diretur. Transaksi asli tetap tersimpan; bila seluruh item
  /// sudah diretur, status penjualan menjadi 'retur'.
  /// Mengembalikan id retur.
  Future<int> createSaleReturn({
    required int saleId,
    required List<ReturnItemInput> items,
    String? alasan,
  }) async {
    if (items.isEmpty) {
      throw StateError('Retur kosong: pilih minimal satu barang.');
    }
    for (final item in items) {
      if (item.jumlah <= 0) {
        throw StateError('Jumlah retur harus lebih dari 0.');
      }
    }
    return transaction(() async {
      final sale = await (select(
        sales,
      )..where((s) => s.id.equals(saleId))).getSingle();
      if (sale.status == 'batal') {
        throw StateError('Penjualan yang dibatalkan tidak bisa diretur.');
      }
      final saleItemsList = await getSaleItems(saleId);
      final hargaByProduct = <int, SaleItem>{};
      for (final si in saleItemsList) {
        if (si.productId != null) hargaByProduct[si.productId!] = si;
      }
      final masihBisa = await getReturnableQuantities(saleId);
      for (final item in items) {
        if (item.productId == null ||
            !hargaByProduct.containsKey(item.productId)) {
          throw StateError('Barang retur bukan bagian dari penjualan ini.');
        }
        final sisa = masihBisa[item.productId] ?? 0;
        if (item.jumlah > sisa) {
          throw StateError(
            'Jumlah retur melebihi jumlah yang masih bisa diretur.',
          );
        }
      }
      final total = items.fold<int>(0, (sum, item) {
        final harga = hargaByProduct[item.productId!]!.hargaSnapshot;
        return sum + (harga * item.jumlah).round();
      });
      final semuaLayak = items.every((i) => i.layakJual);
      final semuaRusak = items.every((i) => !i.layakJual);
      final kondisi = semuaLayak
          ? 'layak_jual'
          : semuaRusak
          ? 'rusak'
          : 'campuran';
      final now = DateTime.now();

      final returnId = await into(returns).insert(
        ReturnsCompanion.insert(
          saleId: saleId,
          tanggal: Value(now),
          alasan: Value(alasan?.trim().isEmpty == true ? null : alasan?.trim()),
          kondisi: Value(kondisi),
          total: Value(total),
        ),
      );

      for (final item in items) {
        await into(returnItems).insert(
          ReturnItemsCompanion.insert(
            returnId: returnId,
            productId: Value(item.productId),
            namaSnapshot:
                hargaByProduct[item.productId!]!.namaSnapshot,
            jumlah: item.jumlah,
            layakJual: Value(item.layakJual),
          ),
        );
        if (!item.layakJual) continue;
        final product = await (select(products)
              ..where((p) => p.id.equals(item.productId!)))
            .getSingle();
        if (product.jenis == JenisProduk.jasa) continue;
        await _ubahStok(
          productId: product.id,
          delta: item.jumlah,
          jenis: 'retur',
          referensi: sale.nomor,
          tanggal: now,
          catatan: 'Retur ${sale.nomor}',
        );
      }

      // Uang kembali ke pelanggan: kas berkurang (tunai) atau
      // piutang berkurang (kredit).
      if (sale.metode == 'tunai') {
        await _sesuaikanKas(
          delta: -total,
          kategori: 'retur_penjualan',
          referensi: sale.nomor,
          tanggal: now,
          catatan: 'Retur ${sale.nomor}',
        );
      } else if (sale.metode == 'kredit') {
        final debt = await (select(
          debts,
        )..where((d) => d.saleId.equals(saleId))).getSingleOrNull();
        if (debt != null && debt.status != 'batal') {
          final sisaBaru = (debt.sisa - total).clamp(0, debt.sisa);
          await (update(debts)..where((d) => d.id.equals(debt.id))).write(
            DebtsCompanion(
              sisa: Value(sisaBaru),
              status: Value(sisaBaru == 0 ? 'lunas' : 'belum_lunas'),
            ),
          );
        }
      }

      // Bila seluruh item sudah diretur, tandai penjualan diretur.
      final sisaSesudah = await getReturnableQuantities(saleId);
      if (sisaSesudah.values.every((sisa) => sisa <= 0)) {
        await (update(sales)..where((s) => s.id.equals(saleId))).write(
          const SalesCompanion(status: Value('retur')),
        );
      }
      return returnId;
    });
  }

  /// Simpan satu retur pembelian secara atomik: baris retur +
  /// item, stok berkurang + riwayat stok, dan penyesuaian uang:
  /// kas bertambah bila pembelian tunai (uang kembali dari
  /// supplier), hutang berkurang bila pembelian kredit.
  /// Mengembalikan id retur pembelian.
  Future<int> createPurchaseReturn({
    required int purchaseId,
    required List<PurchaseReturnItemInput> items,
    String? alasan,
  }) async {
    if (items.isEmpty) {
      throw StateError('Retur kosong: pilih minimal satu barang.');
    }
    for (final item in items) {
      if (item.jumlah <= 0) {
        throw StateError('Jumlah retur harus lebih dari 0.');
      }
    }
    return transaction(() async {
      final purchase = await (select(
        purchases,
      )..where((p) => p.id.equals(purchaseId))).getSingle();
      final purchaseItemsList = await getPurchaseItems(purchaseId);
      final hargaByProduct = <int, PurchaseItem>{};
      for (final pi in purchaseItemsList) {
        if (pi.productId != null) hargaByProduct[pi.productId!] = pi;
      }
      final masihBisa = await getReturnablePurchaseQuantities(purchaseId);
      for (final item in items) {
        if (item.productId == null ||
            !hargaByProduct.containsKey(item.productId)) {
          throw StateError('Barang retur bukan bagian dari pembelian ini.');
        }
        final sisa = masihBisa[item.productId] ?? 0;
        if (item.jumlah > sisa) {
          throw StateError(
            'Jumlah retur melebihi jumlah yang masih bisa diretur.',
          );
        }
      }
      final total = items.fold<int>(0, (sum, item) {
        final harga = hargaByProduct[item.productId!]!.hargaBeli;
        return sum + (harga * item.jumlah).round();
      });
      final now = DateTime.now();

      final returnId = await into(purchaseReturns).insert(
        PurchaseReturnsCompanion.insert(
          purchaseId: purchaseId,
          tanggal: Value(now),
          alasan: Value(alasan?.trim().isEmpty == true ? null : alasan?.trim()),
          total: Value(total),
        ),
      );

      for (final item in items) {
        await into(purchaseReturnItems).insert(
          PurchaseReturnItemsCompanion.insert(
            purchaseReturnId: returnId,
            productId: Value(item.productId),
            namaSnapshot:
                hargaByProduct[item.productId!]!.namaSnapshot,
            jumlah: item.jumlah,
          ),
        );
        final product = await (select(products)
              ..where((p) => p.id.equals(item.productId!)))
            .getSingle();
        if (product.jenis == JenisProduk.jasa) continue;
        await _ubahStok(
          productId: product.id,
          delta: -item.jumlah,
          jenis: 'retur_pembelian',
          referensi: purchase.nomor,
          tanggal: now,
          catatan: 'Retur pembelian ${purchase.nomor}',
        );
      }

      if (purchase.metode == 'tunai') {
        await _sesuaikanKas(
          delta: total,
          kategori: 'retur_pembelian',
          referensi: purchase.nomor,
          tanggal: now,
          catatan: 'Retur pembelian ${purchase.nomor}',
        );
      } else if (purchase.metode == 'kredit') {
        final debt = await (select(
          debts,
        )..where((d) => d.purchaseId.equals(purchaseId))).getSingleOrNull();
        if (debt != null && debt.status != 'batal') {
          final sisaBaru = (debt.sisa - total).clamp(0, debt.sisa);
          await (update(debts)..where((d) => d.id.equals(debt.id))).write(
            DebtsCompanion(
              sisa: Value(sisaBaru),
              status: Value(sisaBaru == 0 ? 'lunas' : 'belum_lunas'),
            ),
          );
          // Retur yang melunasi hutang -> pembelian ikut lunas.
          if (sisaBaru == 0) {
            await (update(purchases)
                  ..where((p) => p.id.equals(purchaseId)))
                .write(
                  const PurchasesCompanion(statusBayar: Value('lunas')),
                );
          }
        }
      }
      return returnId;
    });
  }

  // ------------------------------------------------------------------
  // Tahap 5 — Hutang & Piutang, Kontak, Keuangan
  // ------------------------------------------------------------------

  /// Semua hutang/piutang, terbaru dulu (id terbesar dulu).
  Stream<List<Debt>> watchDebts() {
    return (select(debts)
          ..orderBy([
            (d) => OrderingTerm(expression: d.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Semua pelanggan, diurutkan berdasarkan nama.
  Stream<List<Customer>> watchCustomers() {
    return (select(customers)
          ..orderBy([(c) => OrderingTerm(expression: c.nama)]))
        .watch();
  }

  /// Semua akun kas/bank, diurutkan berdasarkan nama.
  Stream<List<CashAccount>> watchCashAccounts() {
    return (select(cashAccounts)
          ..orderBy([(a) => OrderingTerm(expression: a.nama)]))
        .watch();
  }

  /// Semua pergerakan kas, terbaru dulu.
  Stream<List<CashMovement>> watchCashMovements() {
    return (select(cashMovements)
          ..orderBy([
            (m) => OrderingTerm(expression: m.tanggal, mode: OrderingMode.desc),
            (m) => OrderingTerm(expression: m.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Riwayat pembayaran satu hutang/piutang, terlama dulu.
  Future<List<DebtPayment>> getDebtPayments(int debtId) async {
    return (select(debtPayments)
          ..where((p) => p.debtId.equals(debtId))
          ..orderBy([(p) => OrderingTerm(expression: p.tanggal)]))
        .get();
  }

  /// Bayar hutang atau terima piutang secara atomik: baris
  /// `debt_payments` baru, `sudah_dibayar`/`sisa`/`status` hutang
  /// diperbarui, dan riwayat kas ikut tercatat (bayar hutang -> kas
  /// berkurang; terima piutang -> kas bertambah).
  /// - [jumlah] harus > 0. Bila [jumlah] lebih besar dari sisa,
  ///   yang tercatat hanya sebesar sisa (hutang/piutang jadi
  ///   lunas); kelebihannya hanya tampil sebagai kembalian di UI
  ///   dan tidak dicatat.
  /// - Hutang yang sudah lunas atau batal tidak bisa dibayar lagi.
  /// - Pembayaran yang sudah tercatat TIDAK bisa diubah atau dihapus
  ///   (tidak ada metode edit/hapus pembayaran); koreksi hanya lewat
  ///   pencatatan pembayaran baru dengan catatan yang jelas.
  /// - Saldo kas BOLEH menjadi negatif: pembayaran tetap dicatat,
  ///   UI hanya menampilkan peringatan bila saldo akun tidak cukup.
  /// Mengembalikan id pembayaran.
  Future<int> payDebt({
    required int debtId,
    required int jumlah,
    String? metode,
    int? akunId,
    String? catatan,
    DateTime? tanggal,
  }) async {
    if (jumlah <= 0) {
      throw StateError('Jumlah pembayaran harus lebih dari 0.');
    }
    return transaction(() async {
      final debt = await (select(
        debts,
      )..where((d) => d.id.equals(debtId))).getSingle();
      if (debt.status == 'batal') {
        throw StateError('Hutang/piutang yang dibatalkan tidak bisa dibayar.');
      }
      if (debt.status == 'lunas' || debt.sisa <= 0) {
        throw StateError('Hutang/piutang ini sudah lunas.');
      }
      // Nominal boleh lebih besar dari sisa: yang tercatat hanya
      // sebesar sisa (lunas), kelebihannya jadi kembalian di UI.
      final jumlahBayar = jumlah > debt.sisa ? debt.sisa : jumlah;
      final now = tanggal ?? DateTime.now();
      final sisaBaru = debt.sisa - jumlahBayar;

      final paymentId = await into(debtPayments).insert(
        DebtPaymentsCompanion.insert(
          debtId: debtId,
          tanggal: Value(now),
          jumlah: jumlahBayar,
          metode: Value(metode),
          catatan: Value(catatan?.trim().isEmpty == true ? null : catatan?.trim()),
        ),
      );

      await (update(debts)..where((d) => d.id.equals(debtId))).write(
        DebtsCompanion(
          sudahDibayar: Value(debt.sudahDibayar + jumlahBayar),
          sisa: Value(sisaBaru),
          status: Value(sisaBaru == 0 ? 'lunas' : 'belum_lunas'),
        ),
      );

      // Referensi kas: nomor penjualan/pembelian bila ada.
      var referensi = debt.tipe == 'hutang'
          ? 'Hutang #$debtId'
          : 'Piutang #$debtId';
      if (debt.saleId != null) {
        final sale = await (select(
          sales,
        )..where((s) => s.id.equals(debt.saleId!))).getSingleOrNull();
        if (sale != null) referensi = sale.nomor;
      } else if (debt.purchaseId != null) {
        final purchase = await (select(
          purchases,
        )..where((p) => p.id.equals(debt.purchaseId!))).getSingleOrNull();
        if (purchase != null) referensi = purchase.nomor;
      }

      if (debt.tipe == 'hutang') {
        await _sesuaikanKas(
          delta: -jumlahBayar,
          kategori: 'bayar_hutang',
          referensi: referensi,
          tanggal: now,
          akunId: akunId,
          catatan: 'Bayar hutang $referensi',
        );
        // Hutang lunas -> pembelian ikut lunas.
        if (sisaBaru == 0 && debt.purchaseId != null) {
          await (update(purchases)
                ..where((p) => p.id.equals(debt.purchaseId!)))
              .write(
                const PurchasesCompanion(statusBayar: Value('lunas')),
              );
        }
      } else {
        await _sesuaikanKas(
          delta: jumlahBayar,
          kategori: 'terima_piutang',
          referensi: referensi,
          tanggal: now,
          akunId: akunId,
          catatan: 'Terima piutang $referensi',
        );
      }
      return paymentId;
    });
  }

  /// Tambah pelanggan baru. Nama wajib. Mengembalikan id pelanggan.
  Future<int> insertCustomer({
    required String nama,
    String? telepon,
    String? alamat,
    String? catatan,
  }) {
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) {
      throw StateError('Nama pelanggan wajib diisi.');
    }
    return into(customers).insert(
      CustomersCompanion.insert(
        nama: namaBersih,
        telepon: Value(telepon?.trim().isEmpty == true ? null : telepon?.trim()),
        alamat: Value(alamat?.trim().isEmpty == true ? null : alamat?.trim()),
        catatan: Value(catatan?.trim().isEmpty == true ? null : catatan?.trim()),
      ),
    );
  }

  /// Ubah pelanggan yang sudah ada. Nama wajib.
  Future<void> updateCustomer({
    required int id,
    required String nama,
    String? telepon,
    String? alamat,
    String? catatan,
  }) async {
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) {
      throw StateError('Nama pelanggan wajib diisi.');
    }
    await (update(customers)..where((c) => c.id.equals(id))).write(
      CustomersCompanion(
        nama: Value(namaBersih),
        telepon: Value(telepon?.trim().isEmpty == true ? null : telepon?.trim()),
        alamat: Value(alamat?.trim().isEmpty == true ? null : alamat?.trim()),
        catatan: Value(catatan?.trim().isEmpty == true ? null : catatan?.trim()),
      ),
    );
  }

  /// Hapus pelanggan — hanya bila belum pernah dipakai transaksi.
  /// Dipakai di penjualan (sebagai pelanggan) atau piutang:
  /// hapus ditolak supaya riwayat tetap utuh. Pelanggan yang dibuat
  /// otomatis dari Kasir kredit muncul di daftar Kontak dan ikut
  /// aturan ini.
  Future<void> deleteCustomer(int id) async {
    final dipakaiPenjualan = await (select(
      sales,
    )..where((s) => s.pelangganId.equals(id))).getSingleOrNull();
    if (dipakaiPenjualan != null) {
      throw StateError(
        'Pelanggan ini sudah dipakai di penjualan dan tidak bisa dihapus.',
      );
    }
    final dipakaiPiutang = await (select(debts)
          ..where((d) => d.tipe.equals('piutang'))
          ..where((d) => d.kontakId.equals(id)))
        .getSingleOrNull();
    if (dipakaiPiutang != null) {
      throw StateError(
        'Pelanggan ini masih punya piutang dan tidak bisa dihapus.',
      );
    }
    await (delete(customers)..where((c) => c.id.equals(id))).go();
  }

  /// Ubah supplier yang sudah ada. Nama wajib.
  Future<void> updateSupplier({
    required int id,
    required String nama,
    String? telepon,
    String? alamat,
    String? catatan,
  }) async {
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) {
      throw StateError('Nama supplier wajib diisi.');
    }
    await (update(suppliers)..where((s) => s.id.equals(id))).write(
      SuppliersCompanion(
        nama: Value(namaBersih),
        telepon: Value(telepon?.trim().isEmpty == true ? null : telepon?.trim()),
        alamat: Value(alamat?.trim().isEmpty == true ? null : alamat?.trim()),
        catatan: Value(catatan?.trim().isEmpty == true ? null : catatan?.trim()),
      ),
    );
  }

  /// Hapus supplier — hanya bila belum pernah dipakai transaksi.
  /// Dipakai di pembelian atau hutang: hapus ditolak supaya riwayat
  /// tetap utuh.
  Future<void> deleteSupplier(int id) async {
    final dipakaiPembelian = await (select(
      purchases,
    )..where((p) => p.supplierId.equals(id))).getSingleOrNull();
    if (dipakaiPembelian != null) {
      throw StateError(
        'Supplier ini sudah dipakai di pembelian dan tidak bisa dihapus.',
      );
    }
    final dipakaiHutang = await (select(debts)
          ..where((d) => d.tipe.equals('hutang'))
          ..where((d) => d.kontakId.equals(id)))
        .getSingleOrNull();
    if (dipakaiHutang != null) {
      throw StateError(
        'Supplier ini masih punya hutang dan tidak bisa dihapus.',
      );
    }
    await (delete(suppliers)..where((s) => s.id.equals(id))).go();
  }

  /// Tambah akun kas/bank baru (misalnya "Bank BCA"). Nama wajib dan
  /// belum dipakai akun lain. Saldo awal tidak boleh negatif.
  /// Mengembalikan id akun.
  Future<int> insertCashAccount({
    required String nama,
    int saldoAwal = 0,
  }) async {
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) {
      throw StateError('Nama akun wajib diisi.');
    }
    if (saldoAwal < 0) {
      throw StateError('Saldo awal tidak boleh negatif.');
    }
    final duplikat = await (select(
      cashAccounts,
    )..where((a) => a.nama.equals(namaBersih))).getSingleOrNull();
    if (duplikat != null) {
      throw StateError('Akun "$namaBersih" sudah ada.');
    }
    return into(cashAccounts).insert(
      CashAccountsCompanion.insert(nama: namaBersih, saldo: Value(saldoAwal)),
    );
  }

  /// Catat pemasukan/pengeluaran manual (bukan dari penjualan,
  /// pembelian, retur, atau bayar hutang/piutang — transaksi itu
  /// sudah mencatat kas sendiri di metodenya masing-masing, jadi
  /// JANGAN dicatat lagi lewat sini supaya tidak ada pencatatan
  /// ganda). Atomik: saldo akun diperbarui + riwayat kas tercatat.
  /// Saldo BOLEH menjadi negatif; UI memperingatkan bila saldo
  /// akun tidak mencukupi. Mengembalikan id pergerakan kas.
  Future<int> recordCashMovement({
    required int akunId,
    required String tipe,
    String? kategori,
    required int jumlah,
    DateTime? tanggal,
    String? catatan,
    String? referensi,
  }) async {
    if (tipe != 'masuk' && tipe != 'keluar') {
      throw StateError('Tipe pergerakan kas harus masuk atau keluar.');
    }
    if (jumlah <= 0) {
      throw StateError('Jumlah harus lebih dari 0.');
    }
    return transaction(() async {
      final akun = await (select(
        cashAccounts,
      )..where((a) => a.id.equals(akunId))).getSingleOrNull();
      if (akun == null) {
        throw StateError('Akun kas tidak ditemukan.');
      }
      final now = tanggal ?? DateTime.now();
      final delta = tipe == 'masuk' ? jumlah : -jumlah;
      await (update(cashAccounts)..where((a) => a.id.equals(akunId))).write(
        CashAccountsCompanion(saldo: Value(akun.saldo + delta)),
      );
      return into(cashMovements).insert(
        CashMovementsCompanion.insert(
          akunId: akunId,
          tipe: tipe,
          kategori: Value(kategori),
          jumlah: jumlah,
          referensi: Value(referensi),
          tanggal: Value(now),
          catatan: Value(catatan?.trim().isEmpty == true ? null : catatan?.trim()),
        ),
      );
    });
  }

  /// Data awal pertama kali aplikasi dibuka: hanya akun kas "Kas"
  /// (saldo 0) dan pengaturan default (nama toko "Toko Serba Ada",
  /// tema "system"). TIDAK ada lagi produk/kategori/supplier/user
  /// contoh — Bos mengisi datanya sendiri.
  /// Idempotent: tiap item hanya dibuat bila belum ada, jadi
  /// pengaturan yang sudah diubah Bos tidak pernah ditimpa. Pemicu
  /// lama (produk kosong) diganti pemeriksaan per item, supaya Kas
  /// + pengaturan tetap terjamin di instalasi baru yang kosong
  /// maupun di database lama yang produknya sudah dihapus semua.
  Future<void> seedIfEmpty() async {
    await transaction(() async {
      final kas = await (select(
        cashAccounts,
      )..where((a) => a.nama.equals('Kas'))).getSingleOrNull();
      if (kas == null) {
        await into(cashAccounts).insert(
          CashAccountsCompanion.insert(nama: 'Kas', saldo: const Value(0)),
        );
      }
      if (await getSetting('toko_nama') == null) {
        await upsertSetting('toko_nama', 'Toko Serba Ada');
      }
      if (await getSetting('tema') == null) {
        await upsertSetting('tema', 'system');
      }
    });
  }
}
