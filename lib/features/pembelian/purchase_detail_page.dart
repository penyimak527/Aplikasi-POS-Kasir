import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../kasir/receipt.dart';
import 'purchase_return_page.dart';

/// Detail satu pembelian: supplier, item + harga beli, total,
/// metode, serta riwayat retur pembelian dan tombol retur.
class PurchaseDetailPage extends ConsumerStatefulWidget {
  const PurchaseDetailPage({super.key, required this.purchaseId});

  final int purchaseId;

  @override
  ConsumerState<PurchaseDetailPage> createState() =>
      _PurchaseDetailPageState();
}

class _PurchaseDetailPageState extends ConsumerState<PurchaseDetailPage> {
  Future<List<({PurchaseReturn retur, List<PurchaseReturnItem> items})>>
  _muatRetur(AppDatabase db) async {
    final returs = await db.getPurchaseReturns(widget.purchaseId);
    final hasil = <({PurchaseReturn retur, List<PurchaseReturnItem> items})>[];
    for (final retur in returs) {
      hasil.add((
        retur: retur,
        items: await db.getPurchaseReturnItems(retur.id),
      ));
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(databaseProvider);
    final suppliersAsync = ref.watch(suppliersProvider);
    final productsAsync = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pembelian')),
      body: FutureBuilder<({Purchase purchase, List<PurchaseItem> items})>(
        future: db.getPurchaseWithItems(widget.purchaseId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text('Gagal memuat pembelian: ${snapshot.error}'),
            );
          }
          final purchase = snapshot.data!.purchase;
          final items = snapshot.data!.items;
          final suppliers = suppliersAsync.valueOrNull;
          final namaSupplier = purchase.supplierId == null
              ? 'Tanpa supplier'
              : (suppliers
                      ?.where((s) => s.id == purchase.supplierId)
                      .firstOrNull
                      ?.nama ??
                  'Supplier #${purchase.supplierId}');
          final products = productsAsync.valueOrNull;
          final namaProduk = <int, String>{
            for (final p in products ?? []) p.id: p.nama,
          };
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            purchase.nomor,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Chip(label: Text(labelMetode(purchase.metode))),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(formatTanggalWaktu(purchase.tanggal)),
                      Text('Supplier: $namaSupplier'),
                      if (purchase.metode == 'kredit')
                        Text(
                          'Status bayar: ${purchase.statusBayar == 'lunas' ? 'Lunas' : 'Belum Lunas'}',
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Barang',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                          '${formatRupiah(item.hargaBeli)} x '
                          '${formatJumlah(item.jumlah)}',
                        ),
                        trailing: Text(
                          formatRupiah(item.subtotal),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    const Divider(),
                    ListTile(
                      title: const Text(
                        'Total',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Text(
                        formatRupiah(purchase.total),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          PurchaseReturnPage(purchaseId: purchase.id),
                    ),
                  );
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.undo_outlined),
                label: const Text('Retur Pembelian'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Riwayat Retur Pembelian',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              FutureBuilder<
                List<({PurchaseReturn retur, List<PurchaseReturnItem> items})>
              >(
                future: _muatRetur(db),
                builder: (context, returSnapshot) {
                  if (returSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final returs = returSnapshot.data ?? [];
                  if (returs.isEmpty) {
                    return const Card(
                      child: ListTile(
                        title: Text('Belum ada retur pembelian'),
                        subtitle: Text(
                          'Barang yang dikembalikan ke supplier akan '
                          'tampil di sini.',
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final entry in returs)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${formatTanggalWaktu(entry.retur.tanggal)} • '
                                  '${formatRupiah(entry.retur.total)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (entry.retur.alasan != null)
                                  Text('Alasan: ${entry.retur.alasan}'),
                                for (final item in entry.items)
                                  Text(
                                    '- ${namaProduk[item.productId] ?? 'Produk #${item.productId}'}: '
                                    '${formatJumlah(item.jumlah)}',
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
