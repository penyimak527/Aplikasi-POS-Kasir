import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Provider database. Diisi dari main() dengan instance yang sudah di-seed.
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError(
    'databaseProvider harus di-override di main() dengan instance AppDatabase.',
  );
});

/// Semua produk aktif, diperbarui otomatis saat data berubah.
final productsProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(databaseProvider).watchProducts();
});

/// Produk dengan stok menipis (stok <= stok minimum).
final lowStockProductsProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(databaseProvider).watchLowStockProducts();
});

/// Semua kategori.
final categoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(databaseProvider).watchCategories();
});

/// Semua penjualan, terbaru dulu.
final salesProvider = StreamProvider<List<Sale>>((ref) {
  return ref.watch(databaseProvider).watchSales();
});

/// Semua supplier, diurutkan berdasarkan nama.
final suppliersProvider = StreamProvider<List<Supplier>>((ref) {
  return ref.watch(databaseProvider).watchSuppliers();
});

/// Semua pelanggan, diurutkan berdasarkan nama.
final customersProvider = StreamProvider<List<Customer>>((ref) {
  return ref.watch(databaseProvider).watchCustomers();
});

/// Semua hutang/piutang, terbaru dulu.
final debtsProvider = StreamProvider<List<Debt>>((ref) {
  return ref.watch(databaseProvider).watchDebts();
});

/// Semua akun kas/bank.
final cashAccountsProvider = StreamProvider<List<CashAccount>>((ref) {
  return ref.watch(databaseProvider).watchCashAccounts();
});

/// Semua rekening toko untuk pembayaran Transfer.
final rekeningProvider = StreamProvider<List<RekeningData>>((ref) {
  return ref.watch(databaseProvider).watchRekening();
});

/// Semua pergerakan kas, terbaru dulu.
final cashMovementsProvider = StreamProvider<List<CashMovement>>((ref) {
  return ref.watch(databaseProvider).watchCashMovements();
});

/// Semua pembelian, terbaru dulu.
final purchasesProvider = StreamProvider<List<Purchase>>((ref) {
  return ref.watch(databaseProvider).watchPurchases();
});

/// Semua produksi, terbaru dulu.
final productionsProvider = StreamProvider<List<Production>>((ref) {
  return ref.watch(databaseProvider).watchProductions();
});

/// Semua retur penjualan, terbaru dulu.
final returnsProvider = StreamProvider<List<Return>>((ref) {
  return ref.watch(databaseProvider).watchReturns();
});

/// Semua pergerakan stok, terbaru dulu.
final stockMovementsProvider = StreamProvider<List<StockMovement>>((ref) {
  return ref.watch(databaseProvider).watchStockMovements();
});

/// Item-item dari satu penjualan.
final saleItemsProvider = StreamProvider.family<List<SaleItem>, int>((
  ref,
  saleId,
) {
  return ref.watch(databaseProvider).watchSaleItems(saleId);
});

/// Produk terlaris berdasarkan penjualan selesai.
final topSellingProductsProvider =
    StreamProvider<List<({Product product, double terjual})>>((ref) {
      return ref.watch(databaseProvider).watchTopSellingProducts();
    });
