import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../laporan/report_service.dart';
import '../../shared/widgets/empty_state.dart';

/// Produk terlaris, maksimal 5 (provider bawaan memakai limit 3).
final _topSelling5Provider =
    StreamProvider<List<({Product product, double terjual})>>((ref) {
      return ref.watch(databaseProvider).watchTopSellingProducts(limit: 5);
    });

/// Estimasi keuntungan hari ini (rumus laporan Keuntungan).
final _keuntunganHariIniProvider = FutureProvider<int>((ref) {
  return keuntunganHariIni(ref.watch(databaseProvider));
});

/// Beranda: dashboard penjualan hari ini, tombol cepat,
/// produk terlaris, stok menipis, dan transaksi terakhir.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lowStockAsync = ref.watch(lowStockProductsProvider);
    final salesAsync = ref.watch(salesProvider);
    final topSellingAsync = ref.watch(_topSelling5Provider);
    final cashAsync = ref.watch(cashMovementsProvider);
    final keuntunganAsync = ref.watch(_keuntunganHariIniProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('POS KASIR'),
            Text(
              'Toko Serba Ada',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Stok menipis',
            onPressed: () => context.go('/menu/stok'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          salesAsync.when(
            loading: () => const _SalesCard(total: 0, jumlah: 0),
            error: (_, _) => const _SalesCard(total: 0, jumlah: 0),
            data: (sales) {
              final hariIni = sales.where(
                (s) => s.status == 'selesai' && isHariIni(s.tanggal),
              );
              return _SalesCard(
                total: hariIni.fold(0, (sum, s) => sum + s.total),
                jumlah: hariIni.length,
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: cashAsync.when(
                  loading: () => const _InfoCard(
                    icon: Icons.trending_down,
                    label: 'Pengeluaran Hari Ini',
                    value: '…',
                  ),
                  error: (_, _) => const _InfoCard(
                    icon: Icons.trending_down,
                    label: 'Pengeluaran Hari Ini',
                    value: 'Rp 0',
                  ),
                  data: (movements) {
                    final keluarHariIni = movements
                        .where(
                          (m) =>
                              m.tipe == 'keluar' && isHariIni(m.tanggal),
                        )
                        .fold<int>(0, (sum, m) => sum + m.jumlah);
                    return _InfoCard(
                      icon: Icons.trending_down,
                      label: 'Pengeluaran Hari Ini',
                      value: formatRupiah(keluarHariIni),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: keuntunganAsync.when(
                  loading: () => const _InfoCard(
                    icon: Icons.trending_up,
                    label: 'Estimasi Keuntungan',
                    value: '…',
                  ),
                  error: (_, _) => const _InfoCard(
                    icon: Icons.trending_up,
                    label: 'Estimasi Keuntungan',
                    value: 'Rp 0',
                  ),
                  data: (keuntungan) => _InfoCard(
                    icon: Icons.trending_up,
                    label: 'Estimasi Keuntungan',
                    value: formatRupiah(keuntungan),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Aksi Cepat',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _QuickButton(
                icon: Icons.point_of_sale,
                label: 'Penjualan Baru',
                onTap: () => context.go('/kasir'),
              ),
              _QuickButton(
                icon: Icons.add_box_outlined,
                label: 'Tambah Produk',
                onTap: () => context.go('/produk'),
              ),
              _QuickButton(
                icon: Icons.inventory_2_outlined,
                label: 'Stok Masuk',
                onTap: () => context.go('/menu/stok'),
              ),
              _QuickButton(
                icon: Icons.bar_chart_outlined,
                label: 'Lihat Laporan',
                onTap: () => context.go('/menu/laporan'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Produk Terlaris',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          topSellingAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text('Gagal memuat produk: $error'),
            data: (top) {
              if (top.isEmpty) {
                return const EmptyState(
                  icon: Icons.trending_up_outlined,
                  title: 'Belum ada penjualan',
                  message: 'Produk terlaris akan tampil setelah ada penjualan.',
                );
              }
              return Card(
                child: Column(
                  children: [
                    for (final entry in top)
                      ListTile(
                        leading: const Icon(Icons.shopping_bag_outlined),
                        title: Text(entry.product.nama),
                        trailing: Text(
                          '${formatJumlah(entry.terjual)} ${entry.product.satuan}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const Text(
            'Stok Menipis',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          lowStockAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text('Gagal memuat stok: $error'),
            data: (products) {
              if (products.isEmpty) {
                return const Card(
                  child: ListTile(
                    leading: Icon(Icons.check_circle_outline),
                    title: Text('Stok aman'),
                    subtitle: Text('Tidak ada produk yang menipis.'),
                  ),
                );
              }
              return Card(
                child: Column(
                  children: [
                    for (final product in products.take(5))
                      ListTile(
                        leading: const Icon(Icons.warning_amber_outlined),
                        title: Text(product.nama),
                        subtitle: Text(
                          'Stok: ${formatJumlah(product.stok)} ${product.satuan}',
                        ),
                        trailing: const Chip(label: Text('Menipis')),
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.go('/produk'),
                        child: const Text('Lihat Selengkapnya'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const Text(
            'Transaksi Terakhir',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          salesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text('Gagal memuat transaksi: $error'),
            data: (sales) {
              if (sales.isEmpty) {
                return const Card(
                  child: ListTile(
                    leading: Icon(Icons.receipt_long_outlined),
                    title: Text('Belum ada transaksi hari ini'),
                    subtitle: Text('Transaksi pertama akan tampil di sini.'),
                  ),
                );
              }
              return Card(
                child: Column(
                  children: [
                    for (final sale in sales.take(5))
                      ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: Text(sale.nomor),
                        subtitle: Text(formatTanggalWaktu(sale.tanggal)),
                        trailing: Text(
                          formatRupiah(sale.total),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.go('/transaksi'),
                        child: const Text('Lihat Selengkapnya'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SalesCard extends StatelessWidget {
  const _SalesCard({required this.total, required this.jumlah});

  final int total;
  final int jumlah;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Penjualan Hari Ini',
                    style: TextStyle(color: colorScheme.onPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(total),
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$jumlah transaksi',
                    style: TextStyle(color: colorScheme.onPrimary),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.storefront_outlined,
              size: 48,
              color: colorScheme.onPrimary.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickButton extends StatelessWidget {
  const _QuickButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            CircleAvatar(
              radius: 26,
              child: Icon(icon),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
