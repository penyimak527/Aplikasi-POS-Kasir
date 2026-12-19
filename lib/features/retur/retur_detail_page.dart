import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import 'retur_labels.dart';

/// Detail satu retur penjualan: penjualan asal, barang yang diretur
/// beserta kondisi tiap barang, alasan, dan total.
class ReturnDetailPage extends ConsumerWidget {
  const ReturnDetailPage({super.key, required this.returnId});

  final int returnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final productsAsync = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Retur')),
      body: FutureBuilder<Return>(
        future: (db.select(
          db.returns,
        )..where((r) => r.id.equals(returnId))).getSingle(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text('Gagal memuat retur: ${snapshot.error}'),
            );
          }
          final retur = snapshot.data!;
          return FutureBuilder<List<ReturnItem>>(
            future: db.getReturnItems(returnId),
            builder: (context, itemsSnapshot) {
              final items = itemsSnapshot.data ?? [];
              final products = productsAsync.valueOrNull;
              final namaProduk = <int, String>{
                for (final p in products ?? []) p.id: p.nama,
              };
              return FutureBuilder<Sale>(
                future: (db.select(
                  db.sales,
                )..where((s) => s.id.equals(retur.saleId))).getSingle(),
                builder: (context, saleSnapshot) {
                  final sale = saleSnapshot.data;
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sale?.nomor ??
                                    'Penjualan #${retur.saleId}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(formatTanggalWaktu(retur.tanggal)),
                              Text(
                                'Kondisi: ${labelKondisiRetur(retur.kondisi)}',
                              ),
                              if (retur.alasan != null)
                                Text('Alasan: ${retur.alasan}'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Barang yang Diretur',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Column(
                          children: [
                            for (final item in items)
                              ListTile(
                                title: Text(
                                  namaProduk[item.productId] ??
                                      'Produk #${item.productId}',
                                ),
                                subtitle: Text(
                                  '${formatJumlah(item.jumlah)} • '
                                  '${item.layakJual ? 'Layak Jual (kembali ke stok)' : 'Rusak (tidak kembali ke stok)'}',
                                ),
                              ),
                            const Divider(),
                            ListTile(
                              title: const Text(
                                'Total Retur',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              trailing: Text(
                                formatRupiah(retur.total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Penjualan asli tetap tersimpan dan tidak dihapus.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
