import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pagination_controls.dart';
import '../kasir/receipt.dart';
import 'purchase_detail_page.dart';
import 'purchase_form_page.dart';

/// Pembelian: daftar pembelian dari supplier, terbaru dulu.
/// Ketuk satu pembelian untuk melihat detail dan retur pembelian.
class PembelianPage extends ConsumerStatefulWidget {
  const PembelianPage({super.key});

  @override
  ConsumerState<PembelianPage> createState() => _PembelianPageState();
}

class _PembelianPageState extends ConsumerState<PembelianPage> {
  int _halaman = 1;
  int _perHalaman = 10;

  @override
  Widget build(BuildContext context) {
    final purchasesAsync = ref.watch(purchasesProvider);
    final suppliersAsync = ref.watch(suppliersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Pembelian')),
      body: purchasesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Gagal memuat pembelian: $error')),
        data: (purchases) {
          if (purchases.isEmpty) {
            return const EmptyState(
              icon: Icons.local_shipping_outlined,
              title: 'Belum ada pembelian',
              message: 'Pembelian dari supplier akan tampil di sini.',
            );
          }
          final suppliers = suppliersAsync.valueOrNull;
          final namaSupplier = <int, String>{
            for (final s in suppliers ?? []) s.id: s.nama,
          };
          final totalHalaman = hitungTotalHalaman(
            purchases.length,
            _perHalaman,
          );
          final halamanAktif = _halaman.clamp(1, totalHalaman);
          final tampil = purchases
              .skip((halamanAktif - 1) * _perHalaman)
              .take(_perHalaman)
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
                          '${labelMetode(purchase.metode)}'
                          '${purchase.metode == 'kredit' ? ' • ${purchase.statusBayar == 'lunas' ? 'Lunas' : 'Belum Lunas'}' : ''}',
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
              // Padding bawah supaya kontrol tidak tertutup
              // FloatingActionButton di kanan bawah.
              Padding(
                padding: const EdgeInsets.only(bottom: 72),
                child: PaginationControls(
                  currentPage: halamanAktif,
                  totalPages: totalHalaman,
                  onPageChanged: (page) => setState(() => _halaman = page),
                  perPage: _perHalaman,
                  onPerPageChanged: (value) => setState(() {
                    _perHalaman = value;
                    _halaman = 1;
                  }),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const PurchaseFormPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Pembelian Baru'),
      ),
    );
  }
}
