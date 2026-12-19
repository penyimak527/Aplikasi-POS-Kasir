import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pagination_controls.dart';
import 'production_form_page.dart';

/// Tanggal kedaluwarsa hasil produksi (kolom `kedaluwarsa` di tabel
/// Productions, skema v5). Null bila produksi tidak punya exp.
DateTime? _kedaluwarsaProduksi(Production production) {
  return production.kedaluwarsa;
}

String _formatTanggalSingkat(DateTime tanggal) {
  final hari = tanggal.day.toString().padLeft(2, '0');
  final bulan = tanggal.month.toString().padLeft(2, '0');
  return '$hari/$bulan/${tanggal.year}';
}

/// Produksi: daftar produksi sederhana, terbaru dulu.
/// Ketuk tombol + untuk mencatat produksi baru.
class ProduksiPage extends ConsumerStatefulWidget {
  const ProduksiPage({super.key});

  @override
  ConsumerState<ProduksiPage> createState() => _ProduksiPageState();
}

class _ProduksiPageState extends ConsumerState<ProduksiPage> {
  int _halaman = 1;
  int _perHalaman = 10;

  @override
  Widget build(BuildContext context) {
    final productionsAsync = ref.watch(productionsProvider);
    final productsAsync = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Produksi')),
      body: productionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Gagal memuat produksi: $error')),
        data: (productions) {
          if (productions.isEmpty) {
            return const EmptyState(
              icon: Icons.bakery_dining_outlined,
              title: 'Belum ada produksi',
              message:
                  'Produksi produk buatan sendiri akan tampil di sini. '
                  'Bahan baku tidak dikurangi di tahap ini.',
            );
          }
          final products = productsAsync.valueOrNull;
          final namaProduk = <int, String>{
            for (final p in products ?? []) p.id: p.nama,
          };
          final satuanProduk = <int, String>{
            for (final p in products ?? []) p.id: p.satuan,
          };
          final totalHalaman = hitungTotalHalaman(
            productions.length,
            _perHalaman,
          );
          final halamanAktif = _halaman.clamp(1, totalHalaman);
          final tampil = productions
              .skip((halamanAktif - 1) * _perHalaman)
              .take(_perHalaman)
              .toList();
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: tampil.length,
                  itemBuilder: (context, index) {
                    final production = tampil[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.bakery_dining_outlined),
                        title: Text(
                          '${production.nomor} — '
                          '${namaProduk[production.productId] ?? 'Produk #${production.productId}'}',
                        ),
                        subtitle: Text(
                          '${formatJumlah(production.jumlah)} '
                          '${satuanProduk[production.productId] ?? ''} • '
                          '${formatTanggalWaktu(production.tanggal)}'
                          '${production.totalBiaya != null ? ' • Biaya ${formatRupiah(production.totalBiaya!)}' : ''}'
                          '${production.hargaModalHasil != null ? ' • Modal ${formatRupiah(production.hargaModalHasil!)}/pcs' : ''}'
                          '${_kedaluwarsaProduksi(production) != null ? ' • Exp: ${_formatTanggalSingkat(_kedaluwarsaProduksi(production)!)}' : ''}',
                        ),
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
            MaterialPageRoute(builder: (context) => const ProductionFormPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Produksi Baru'),
      ),
    );
  }
}
