import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pagination_controls.dart';
import 'retur_detail_page.dart';
import 'retur_labels.dart';

/// Retur Penjualan: daftar semua retur penjualan, terbaru dulu.
/// Retur baru dibuat dari detail transaksi penjualan.
class ReturPage extends ConsumerStatefulWidget {
  const ReturPage({super.key});

  @override
  ConsumerState<ReturPage> createState() => _ReturPageState();
}

class _ReturPageState extends ConsumerState<ReturPage> {
  int _halaman = 1;
  int _perHalaman = 10;

  @override
  Widget build(BuildContext context) {
    final returnsAsync = ref.watch(returnsProvider);
    final salesAsync = ref.watch(salesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Retur Penjualan')),
      body: returnsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Gagal memuat retur: $error')),
        data: (returns) {
          if (returns.isEmpty) {
            return const EmptyState(
              icon: Icons.undo_outlined,
              title: 'Belum ada retur',
              message:
                  'Retur dibuat dari detail transaksi penjualan di menu '
                  'Transaksi.',
            );
          }
          final sales = salesAsync.valueOrNull;
          final nomorPenjualan = <int, String>{
            for (final s in sales ?? []) s.id: s.nomor,
          };
          final totalHalaman = hitungTotalHalaman(returns.length, _perHalaman);
          final halamanAktif = _halaman.clamp(1, totalHalaman);
          final tampil = returns
              .skip((halamanAktif - 1) * _perHalaman)
              .take(_perHalaman)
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
                          '${labelKondisiRetur(retur.kondisi)}'
                          '${retur.alasan != null ? ' • ${retur.alasan}' : ''}',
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
                onPageChanged: (page) => setState(() => _halaman = page),
                perPage: _perHalaman,
                onPerPageChanged: (value) => setState(() {
                  _perHalaman = value;
                  _halaman = 1;
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
