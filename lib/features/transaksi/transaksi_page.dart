import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pagination_controls.dart';
import '../kasir/receipt.dart';
import '../pembelian/purchase_detail_page.dart';
import '../retur/retur_detail_page.dart';
import '../retur/retur_labels.dart';
import 'sale_detail_page.dart';

/// Transaksi: riwayat penjualan, pembelian, dan retur dari database,
/// dengan pencarian dan filter status (tab Penjualan).
class TransaksiPage extends ConsumerStatefulWidget {
  const TransaksiPage({super.key});

  @override
  ConsumerState<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends ConsumerState<TransaksiPage> {
  String _query = '';
  String _status = 'Semua';
  int _halamanPenjualan = 1;
  int _halamanPembelian = 1;
  int _halamanRetur = 1;
  int _perHalaman = 10;

  void _resetHalaman() {
    _halamanPenjualan = 1;
    _halamanPembelian = 1;
    _halamanRetur = 1;
  }

  @override
  Widget build(BuildContext context) {
    final salesAsync = ref.watch(salesProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Transaksi'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Penjualan'),
              Tab(text: 'Pembelian'),
              Tab(text: 'Retur'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari transaksi / nota...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() {
                  _query = value;
                  _resetHalaman();
                }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final status in ['Semua', 'Selesai', 'Batal', 'Retur'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(status),
                        selected: _status == status,
                        onSelected: (_) => setState(() {
                          _status = status;
                          _resetHalaman();
                        }),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: TabBarView(
                children: [
                  salesAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) =>
                        Center(child: Text('Gagal memuat transaksi: $error')),
                    data: (sales) {
                      final query = _query.toLowerCase();
                      final filtered = sales.where((sale) {
                        if (_status == 'Selesai' && sale.status != 'selesai') {
                          return false;
                        }
                        if (_status == 'Batal' && sale.status != 'batal') {
                          return false;
                        }
                        if (_status == 'Retur' && sale.status != 'retur') {
                          return false;
                        }
                        if (query.isEmpty) return true;
                        return sale.nomor.toLowerCase().contains(query) ||
                            labelMetode(sale.metode)
                                .toLowerCase()
                                .contains(query);
                      }).toList();
                      if (filtered.isEmpty) {
                        return const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'Belum ada penjualan',
                          message: 'Penjualan pertama dari Kasir akan tampil di sini.',
                        );
                      }
                      final totalHalaman = hitungTotalHalaman(
                        filtered.length,
                        _perHalaman,
                      );
                      final halamanAktif = _halamanPenjualan.clamp(
                        1,
                        totalHalaman,
                      );
                      final tampil = filtered
                          .skip((halamanAktif - 1) * _perHalaman)
                          .take(_perHalaman)
                          .toList();
                      return Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              itemCount: tampil.length,
                              itemBuilder: (context, index) {
                                final sale = tampil[index];
                                final batal = sale.status == 'batal';
                                final diretur = sale.status == 'retur';
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.receipt_long_outlined,
                                    ),
                                    title: Text(
                                      sale.nomor,
                                      style: TextStyle(
                                        decoration: batal
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${formatTanggalWaktu(sale.tanggal)} • '
                                      '${labelMetode(sale.metode)}'
                                      '${batal ? ' • Batal' : ''}'
                                      '${diretur ? ' • Diretur' : ''}',
                                    ),
                                    trailing: Text(
                                      formatRupiah(sale.total),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              SaleDetailPage(saleId: sale.id),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                          PaginationControls(
                            currentPage: halamanAktif,
                            totalPages: totalHalaman,
                            onPageChanged: (page) =>
                                setState(() => _halamanPenjualan = page),
                            perPage: _perHalaman,
                            onPerPageChanged: (value) => setState(() {
                              _perHalaman = value;
                              _resetHalaman();
                            }),
                          ),
                        ],
                      );
                    },
                  ),
                  _PembelianTab(
                    query: _query,
                    currentPage: _halamanPembelian,
                    perPage: _perHalaman,
                    onPageChanged: (page) =>
                        setState(() => _halamanPembelian = page),
                    onPerPageChanged: (value) => setState(() {
                      _perHalaman = value;
                      _resetHalaman();
                    }),
                  ),
                  _ReturTab(
                    query: _query,
                    currentPage: _halamanRetur,
                    perPage: _perHalaman,
                    onPageChanged: (page) =>
                        setState(() => _halamanRetur = page),
                    onPerPageChanged: (value) => setState(() {
                      _perHalaman = value;
                      _resetHalaman();
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab Pembelian di Transaksi: daftar pembelian, ketuk untuk detail.
class _PembelianTab extends ConsumerWidget {
  const _PembelianTab({
    required this.query,
    required this.currentPage,
    required this.perPage,
    required this.onPageChanged,
    required this.onPerPageChanged,
  });

  final String query;
  final int currentPage;
  final int perPage;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPerPageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchasesAsync = ref.watch(purchasesProvider);
    final suppliersAsync = ref.watch(suppliersProvider);
    return purchasesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text('Gagal memuat pembelian: $error')),
      data: (purchases) {
        final q = query.toLowerCase();
        final suppliers = suppliersAsync.valueOrNull;
        final namaSupplier = <int, String>{
          for (final s in suppliers ?? []) s.id: s.nama,
        };
        final filtered = purchases.where((p) {
          if (q.isEmpty) return true;
          return p.nomor.toLowerCase().contains(q) ||
              (namaSupplier[p.supplierId] ?? '').toLowerCase().contains(q);
        }).toList();
        if (filtered.isEmpty) {
          return const EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Belum ada pembelian',
            message: 'Pembelian dari supplier akan tampil di sini.',
          );
        }
        final totalHalaman = hitungTotalHalaman(filtered.length, perPage);
        final halamanAktif = currentPage.clamp(1, totalHalaman);
        final tampil = filtered
            .skip((halamanAktif - 1) * perPage)
            .take(perPage)
            .toList();
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: tampil.length,
                itemBuilder: (context, index) {
                  final purchase = tampil[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.local_shipping_outlined),
                      title: Text(purchase.nomor),
                      subtitle: Text(
                        '${namaSupplier[purchase.supplierId] ?? 'Tanpa supplier'} • '
                        '${formatTanggalWaktu(purchase.tanggal)} • '
                        '${labelMetode(purchase.metode)}',
                      ),
                      trailing: Text(
                        formatRupiah(purchase.total),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                PurchaseDetailPage(purchaseId: purchase.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            PaginationControls(
              currentPage: halamanAktif,
              totalPages: totalHalaman,
              onPageChanged: onPageChanged,
              perPage: perPage,
              onPerPageChanged: onPerPageChanged,
            ),
          ],
        );
      },
    );
  }
}

/// Tab Retur di Transaksi: daftar retur penjualan, ketuk untuk detail.
class _ReturTab extends ConsumerWidget {
  const _ReturTab({
    required this.query,
    required this.currentPage,
    required this.perPage,
    required this.onPageChanged,
    required this.onPerPageChanged,
  });

  final String query;
  final int currentPage;
  final int perPage;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPerPageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final returnsAsync = ref.watch(returnsProvider);
    final salesAsync = ref.watch(salesProvider);
    return returnsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Gagal memuat retur: $error')),
      data: (returns) {
        final q = query.toLowerCase();
        final sales = salesAsync.valueOrNull;
        final nomorPenjualan = <int, String>{
          for (final s in sales ?? []) s.id: s.nomor,
        };
        final filtered = returns.where((r) {
          if (q.isEmpty) return true;
          return (nomorPenjualan[r.saleId] ?? '').toLowerCase().contains(q) ||
              (r.alasan ?? '').toLowerCase().contains(q);
        }).toList();
        if (filtered.isEmpty) {
          return const EmptyState(
            icon: Icons.undo_outlined,
            title: 'Belum ada retur',
            message: 'Retur penjualan akan tampil di sini.',
          );
        }
        final totalHalaman = hitungTotalHalaman(filtered.length, perPage);
        final halamanAktif = currentPage.clamp(1, totalHalaman);
        final tampil = filtered
            .skip((halamanAktif - 1) * perPage)
            .take(perPage)
            .toList();
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: tampil.length,
                itemBuilder: (context, index) {
                  final retur = tampil[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.undo_outlined),
                      title: Text(
                        nomorPenjualan[retur.saleId] ??
                            'Penjualan #${retur.saleId}',
                      ),
                      subtitle: Text(
                        '${formatTanggalWaktu(retur.tanggal)} • '
                        '${labelKondisiRetur(retur.kondisi)}',
                      ),
                      trailing: Text(
                        formatRupiah(retur.total),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                ReturnDetailPage(returnId: retur.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            PaginationControls(
              currentPage: halamanAktif,
              totalPages: totalHalaman,
              onPageChanged: onPageChanged,
              perPage: perPage,
              onPerPageChanged: onPerPageChanged,
            ),
          ],
        );
      },
    );
  }
}
