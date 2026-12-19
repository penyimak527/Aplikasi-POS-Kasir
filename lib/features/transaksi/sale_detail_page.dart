import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../kasir/receipt.dart';
import '../retur/retur_labels.dart';
import '../retur/sale_return_form_page.dart';

/// Detail satu penjualan: item (snapshot nama + harga), ringkasan
/// bayar, struk (tampilkan lagi / bagikan), retur, dan batalkan
/// transaksi.
class SaleDetailPage extends ConsumerStatefulWidget {
  const SaleDetailPage({super.key, required this.saleId});

  final int saleId;

  @override
  ConsumerState<SaleDetailPage> createState() => _SaleDetailPageState();
}

class _SaleDetailPageState extends ConsumerState<SaleDetailPage> {
  @override
  Widget build(BuildContext context) {
    final db = ref.watch(databaseProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Penjualan')),
      body: FutureBuilder<({Sale sale, List<SaleItem> items})>(
        future: db.getSaleWithItems(widget.saleId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text('Gagal memuat transaksi: ${snapshot.error}'),
            );
          }
          final sale = snapshot.data!.sale;
          final items = snapshot.data!.items;
          final batal = sale.status == 'batal';
          final diretur = sale.status == 'retur';
          final labelStatus = batal
              ? 'Batal'
              : diretur
              ? 'Diretur'
              : 'Selesai';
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
                            sale.nomor,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Chip(
                            label: Text(labelStatus),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(formatTanggalWaktu(sale.tanggal)),
                      Text('Metode: ${labelMetode(sale.metode)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Item',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (final item in items)
                      ListTile(
                        title: Text(item.namaSnapshot),
                        subtitle: Text(
                          '${formatRupiah(item.hargaSnapshot)} x '
                          '${formatJumlah(item.jumlah)}',
                        ),
                        trailing: Text(
                          formatRupiah(item.subtotal),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _Baris(
                        'Subtotal',
                        formatRupiah(sale.subtotal),
                      ),
                      if (sale.diskon > 0)
                        _Baris(
                          'Diskon',
                          '-${formatRupiah(sale.diskon)}',
                        ),
                      _Baris('Total', formatRupiah(sale.total), tebal: true),
                      if (sale.uangDiterima != null)
                        _Baris(
                          'Uang Diterima',
                          formatRupiah(sale.uangDiterima!),
                        ),
                      if (sale.kembalian != null)
                        _Baris(
                          'Kembalian',
                          formatRupiah(sale.kembalian!),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  final tokoNama =
                      await db.getSetting('toko_nama') ?? 'POS KASIR';
                  final tokoAlamat = await db.getSetting('toko_alamat');
                  final tokoTelepon = await db.getSetting('toko_telepon');
                  final kertas =
                      await db.getSetting('printer_kertas') ?? '80mm';
                  final printer =
                      await db.getSetting('printer_nama') ?? 'Belum diatur';
                  final tampilkanHeader =
                      (await db.getSetting('struk_tampilkan_header') ??
                              'true') !=
                          'false';
                  String? pelangganNama;
                  if (sale.pelangganId != null) {
                    final pelanggan = await (db.select(db.customers)
                          ..where((c) => c.id.equals(sale.pelangganId!)))
                        .getSingleOrNull();
                    pelangganNama = pelanggan?.nama;
                  }
                  if (context.mounted) {
                    await showReceiptDialog(
                      context,
                      tokoNama: tokoNama,
                      sale: sale,
                      items: items,
                      pelangganNama: pelangganNama,
                      ukuranKertas: kertas,
                      namaPrinter: printer,
                      tokoAlamat: tampilkanHeader ? tokoAlamat : null,
                      tokoTelepon: tampilkanHeader ? tokoTelepon : null,
                    );
                  }
                },
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Lihat Struk'),
              ),
              const SizedBox(height: 8),
              if (!batal) ...[
                OutlinedButton.icon(
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            SaleReturnFormPage(saleId: sale.id),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                  icon: const Icon(Icons.undo_outlined),
                  label: const Text('Retur Penjualan'),
                ),
                const SizedBox(height: 8),
              ],
              FutureBuilder<List<Return>>(
                future: db.getReturnsForSale(sale.id),
                builder: (context, returSnapshot) {
                  final returs = returSnapshot.data ?? [];
                  if (returs.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Riwayat Retur',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Column(
                          children: [
                            for (final retur in returs)
                              ListTile(
                                leading: const Icon(Icons.undo_outlined),
                                title: Text(
                                  '${formatTanggalWaktu(retur.tanggal)} • '
                                  '${labelKondisiRetur(retur.kondisi)}',
                                ),
                                subtitle: retur.alasan == null
                                    ? null
                                    : Text('Alasan: ${retur.alasan}'),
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
                    ],
                  );
                },
              ),
              if (!batal)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () => _batalkan(context, ref, sale),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Batalkan Transaksi'),
                )
              else
                const Text(
                  'Transaksi ini sudah dibatalkan. Stok sudah dikembalikan '
                  'dan tercatat di riwayat stok.',
                  textAlign: TextAlign.center,
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _batalkan(
    BuildContext context,
    WidgetRef ref,
    Sale sale,
  ) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan transaksi?'),
        content: Text(
          'Transaksi ${sale.nomor} (${formatRupiah(sale.total)}) akan '
          'dibatalkan. Stok barang akan dikembalikan dan pembatalan '
          'tercatat di riwayat. Transaksi tidak dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;
    try {
      await ref.read(databaseProvider).cancelSale(sale.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi dibatalkan.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membatalkan: $e')),
        );
      }
    }
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.label, this.nilai, {this.tebal = false});

  final String label;
  final String nilai;
  final bool tebal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            nilai,
            style: TextStyle(fontWeight: tebal ? FontWeight.bold : null),
          ),
        ],
      ),
    );
  }
}
