import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pagination_controls.dart';
import 'stock_adjust_page.dart';

/// Label jenis pergerakan stok.
String labelJenisStok(String jenis) {
  return switch (jenis) {
    'masuk' => 'Stok Masuk',
    'keluar' => 'Stok Keluar',
    'penyesuaian' => 'Stok Opname',
    'penjualan' => 'Penjualan',
    'pembelian' => 'Pembelian',
    'produksi' => 'Produksi',
    'retur' => 'Retur Penjualan',
    'retur_pembelian' => 'Retur Pembelian',
    'pembatalan' => 'Pembatalan',
    _ => jenis,
  };
}

/// Stok: daftar stok barang (dengan badge Menipis) dan riwayat
/// lengkap pergerakan stok dari `stock_movements`.
class StokPage extends ConsumerStatefulWidget {
  const StokPage({super.key});

  @override
  ConsumerState<StokPage> createState() => _StokPageState();
}

class _StokPageState extends ConsumerState<StokPage> {
  String _query = '';
  int _halamanStok = 1;
  int _halamanRiwayat = 1;
  int _perHalaman = 10;

  void _bukaForm(BuildContext context, String jenis) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => StockAdjustPage(jenis: jenis)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final movementsAsync = ref.watch(stockMovementsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Stok'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Stok Barang'),
              Tab(text: 'Riwayat'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Cari produk...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) => setState(() {
                      _query = value;
                      _halamanStok = 1;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _bukaForm(context, 'masuk'),
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Masuk'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _bukaForm(context, 'keluar'),
                          icon: const Icon(Icons.remove_circle_outline),
                          label: const Text('Keluar'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _bukaForm(context, 'penyesuaian'),
                          icon: const Icon(Icons.tune_outlined),
                          label: const Text('Stok Opname'),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: productsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) =>
                        Center(child: Text('Gagal memuat stok: $error')),
                    data: (products) {
                      final query = _query.toLowerCase();
                      final stokProduk = products
                          .where((p) => p.jenis != JenisProduk.jasa)
                          .where(
                            (p) =>
                                query.isEmpty ||
                                p.nama.toLowerCase().contains(query),
                          )
                          .toList();
                      if (stokProduk.isEmpty) {
                        return const EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'Belum ada produk',
                          message: 'Tambahkan produk dulu di menu Produk.',
                        );
                      }
                      final totalHalaman = hitungTotalHalaman(
                        stokProduk.length,
                        _perHalaman,
                      );
                      final halamanAktif = _halamanStok.clamp(1, totalHalaman);
                      final tampil = stokProduk
                          .skip((halamanAktif - 1) * _perHalaman)
                          .take(_perHalaman)
                          .toList();
                      return Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              itemCount: tampil.length,
                              itemBuilder: (context, index) {
                                final product = tampil[index];
                                final menipis =
                                    product.stok <= product.stokMinimum;
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.inventory_2_outlined,
                                    ),
                                    title: Text(product.nama),
                                    subtitle: Text(
                                      '${JenisProduk.label(product.jenis)} • '
                                      'Min. ${formatJumlah(product.stokMinimum)} '
                                      '${product.satuan}',
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${formatJumlah(product.stok)} '
                                          '${product.satuan}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (menipis)
                                          const Chip(
                                            label: Text('Menipis'),
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          PaginationControls(
                            currentPage: halamanAktif,
                            totalPages: totalHalaman,
                            onPageChanged: (page) =>
                                setState(() => _halamanStok = page),
                            perPage: _perHalaman,
                            onPerPageChanged: (value) => setState(() {
                              _perHalaman = value;
                              _halamanStok = 1;
                              _halamanRiwayat = 1;
                            }),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
            movementsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text('Gagal memuat riwayat: $error')),
              data: (movements) {
                if (movements.isEmpty) {
                  return const EmptyState(
                    icon: Icons.history_outlined,
                    title: 'Belum ada pergerakan stok',
                    message:
                        'Penjualan, pembelian, produksi, dan penyesuaian '
                        'stok akan tercatat di sini.',
                  );
                }
                final products = ref.watch(productsProvider).valueOrNull;
                final namaProduk = <int, String>{
                  for (final p in products ?? []) p.id: p.nama,
                };
                final totalHalaman = hitungTotalHalaman(
                  movements.length,
                  _perHalaman,
                );
                final halamanAktif = _halamanRiwayat.clamp(1, totalHalaman);
                final tampil = movements
                    .skip((halamanAktif - 1) * _perHalaman)
                    .take(_perHalaman)
                    .toList();
                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: tampil.length,
                        itemBuilder: (context, index) {
                          final movement = tampil[index];
                          final delta =
                              movement.stokSesudah - movement.stokSebelum;
                          final bertambah = delta > 0;
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: Icon(
                                bertambah
                                    ? Icons.arrow_circle_up_outlined
                                    : delta < 0
                                    ? Icons.arrow_circle_down_outlined
                                    : Icons.remove_circle_outline,
                                color: bertambah
                                    ? Colors.green
                                    : delta < 0
                                    ? Colors.red
                                    : null,
                              ),
                              title: Text(
                                namaProduk[movement.productId] ??
                                    'Produk #${movement.productId}',
                              ),
                              subtitle: Text(
                                '${labelJenisStok(movement.jenis)} • '
                                '${formatTanggalWaktu(movement.tanggal)}'
                                '${movement.catatan != null ? '\n${movement.catatan}' : ''}',
                              ),
                              isThreeLine: movement.catatan != null,
                              trailing: Text(
                                '${bertambah ? '+' : ''}${formatJumlah(delta)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: bertambah
                                      ? Colors.green
                                      : delta < 0
                                      ? Colors.red
                                      : null,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    PaginationControls(
                      currentPage: halamanAktif,
                      totalPages: totalHalaman,
                      onPageChanged: (page) =>
                          setState(() => _halamanRiwayat = page),
                      perPage: _perHalaman,
                      onPerPageChanged: (value) => setState(() {
                        _perHalaman = value;
                        _halamanStok = 1;
                        _halamanRiwayat = 1;
                      }),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
