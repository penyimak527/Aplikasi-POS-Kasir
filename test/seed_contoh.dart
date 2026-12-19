import 'package:drift/drift.dart';
import 'package:pos_kasir/data/database/app_database.dart';

/// Data contoh lama (5 kategori, 7 produk, 1 user pemilik, 2 supplier)
/// yang dulu diisi `seedIfEmpty()`.
///
/// Sejak skema v5 `seedIfEmpty()` hanya menjamin akun kas "Kas" +
/// pengaturan default, jadi test-test yang butuh produk contoh
/// memanggil helper ini sebagai pengganti. Helper ini idempotent
/// untuk satu database: panggil sekali per setUp.
Future<void> seedContoh(AppDatabase db) async {
  await db.seedIfEmpty();

  final rotiId = await db.into(db.categories).insert(
    CategoriesCompanion.insert(nama: 'Roti'),
  );
  final minumanId = await db.into(db.categories).insert(
    CategoriesCompanion.insert(nama: 'Minuman'),
  );
  final makananId = await db.into(db.categories).insert(
    CategoriesCompanion.insert(nama: 'Makanan'),
  );
  final lainnyaId = await db.into(db.categories).insert(
    CategoriesCompanion.insert(nama: 'Lainnya'),
  );
  final jasaId = await db.into(db.categories).insert(
    CategoriesCompanion.insert(nama: 'Jasa'),
  );

  Future<void> addProduct({
    required String nama,
    required int kategoriId,
    required String jenis,
    required String satuan,
    required int hargaModal,
    required int hargaJual,
    required double stok,
    required double stokMinimum,
  }) async {
    await db.into(db.products).insert(
      ProductsCompanion.insert(
        nama: nama,
        kategoriId: Value(kategoriId),
        jenis: Value(jenis),
        satuan: Value(satuan),
        hargaModal: Value(hargaModal),
        hargaJual: hargaJual,
        stok: Value(stok),
        stokMinimum: Value(stokMinimum),
      ),
    );
  }

  await addProduct(
    nama: 'Roti Coklat',
    kategoriId: rotiId,
    jenis: JenisProduk.produksi,
    satuan: 'Pcs',
    hargaModal: 3000,
    hargaJual: 5000,
    stok: 45,
    stokMinimum: 10,
  );
  await addProduct(
    nama: 'Roti Keju',
    kategoriId: rotiId,
    jenis: JenisProduk.produksi,
    satuan: 'Pcs',
    hargaModal: 3500,
    hargaJual: 5500,
    stok: 32,
    stokMinimum: 10,
  );
  await addProduct(
    nama: 'Aqua 600 ml',
    kategoriId: minumanId,
    jenis: JenisProduk.dagangan,
    satuan: 'Pcs',
    hargaModal: 3000,
    hargaJual: 4000,
    stok: 120,
    stokMinimum: 20,
  );
  await addProduct(
    nama: 'Indomie Goreng',
    kategoriId: makananId,
    jenis: JenisProduk.dagangan,
    satuan: 'Pcs',
    hargaModal: 2500,
    hargaJual: 3500,
    stok: 60,
    stokMinimum: 15,
  );
  await addProduct(
    nama: 'Teh Botol',
    kategoriId: minumanId,
    jenis: JenisProduk.dagangan,
    satuan: 'Pcs',
    hargaModal: 3500,
    hargaJual: 4500,
    stok: 48,
    stokMinimum: 12,
  );
  await addProduct(
    nama: 'Gula 1 kg',
    kategoriId: lainnyaId,
    jenis: JenisProduk.dagangan,
    satuan: 'Pcs',
    hargaModal: 15000,
    hargaJual: 17000,
    stok: 8,
    stokMinimum: 10,
  );
  await addProduct(
    nama: 'Jasa Fotokopi',
    kategoriId: jasaId,
    jenis: JenisProduk.jasa,
    satuan: 'Lembar',
    hargaModal: 0,
    hargaJual: 500,
    stok: 0,
    stokMinimum: 0,
  );

  await db.into(db.users).insert(
    UsersCompanion.insert(nama: 'Pemilik', peran: const Value('pemilik')),
  );
  await db.into(db.suppliers).insert(
    SuppliersCompanion.insert(
      nama: 'Supplier Sembako Jaya',
      telepon: const Value('0812-3456-7890'),
    ),
  );
  await db.into(db.suppliers).insert(
    SuppliersCompanion.insert(
      nama: 'Distributor Minuman ABC',
      telepon: const Value('0813-9876-5432'),
    ),
  );
}
