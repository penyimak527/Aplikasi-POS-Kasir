import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/pagination_controls.dart';
import 'product_excel.dart';
import 'product_form_page.dart';

/// Detail kode/barcode produk (Tahap 6).
///
/// Kode/barcode sudah tampil di daftar (subtitle tiap produk) dan
/// bisa dipakai di Kasir lewat tombol scan (kamera mobile_scanner)
/// atau input kode manual. Dialog ini menampilkan kode besar
/// supaya mudah dipindai/diketik, plus tombol salin. Scan kamera
/// sendiri belum diuji di perangkat nyata (lihat README).
Future<void> showProductBarcodeDialog(BuildContext context, Product product) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(product.nama),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${JenisProduk.label(product.jenis)} • ${product.satuan}'),
          Text(
            formatRupiah(product.hargaJual),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'Kode / Barcode',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          SelectableText(
            product.kode == null || product.kode!.isEmpty
                ? 'Belum ada kode'
                : product.kode!,
            style: const TextStyle(fontSize: 20, letterSpacing: 2),
          ),
          if (product.kode == null || product.kode!.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Produk ini belum punya kode/barcode. Tambahkan lewat '
                'Edit Produk supaya bisa dicari atau dipindai di Kasir.',
                style: TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
      actions: [
        if (product.kode != null && product.kode!.isNotEmpty)
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: product.kode!));
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Kode disalin.')));
              }
            },
            child: const Text('Salin Kode'),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}

/// Produk: daftar master produk dari database dengan pencarian dan
/// tab jenis. Ketuk produk untuk mengedit, tombol + untuk tambah.
class ProdukPage extends ConsumerStatefulWidget {
  const ProdukPage({super.key});

  @override
  ConsumerState<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends ConsumerState<ProdukPage> {
  String _query = '';
  String _tab = 'Semua';
  int _halaman = 1;
  int _perHalaman = 10;

  void _resetHalaman() => _halaman = 1;

  /// Unduh template Excel produk (header + baris contoh).
  Future<void> _downloadTemplate() async {
    try {
      final bytes = buildTemplateProdukBytes();
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Simpan Template Produk',
        fileName: 'template-produk.xlsx',
        bytes: bytes,
      );
      if (uri == null || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Template produk tersimpan.')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal membuat template: $e')));
      }
    }
  }

  /// Import produk dari file Excel. File hanya dibaca — tidak
  /// disimpan ke aplikasi. Menampilkan ringkasan hasil import.
  Future<void> _importExcel() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    final file = picked.singleOrNull;
    if (file == null) return;
    final Uint8List bytes = await file.readAsBytes();
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(child: Text('Mengimpor produk...')),
          ],
        ),
      ),
    );
    HasilImportProduk hasil;
    try {
      hasil = await importProdukExcel(ref.read(databaseProvider), bytes);
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal membaca file Excel: $e')));
      }
      return;
    }
    if (mounted) Navigator.of(context).pop();
    if (!mounted) return;
    final rincian = <String>[
      '${hasil.berhasil} produk ditambahkan.',
      if (hasil.duplikat.isNotEmpty)
        '${hasil.duplikat.length} dilewati (duplikat).',
      if (hasil.gagal.isNotEmpty) '${hasil.gagal.length} gagal dibaca.',
    ];
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Selesai'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(rincian.join('\n')),
              if (hasil.duplikat.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Dilewati (duplikat):',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                for (final d in hasil.duplikat) Text('• $d'),
              ],
              if (hasil.gagal.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Gagal:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                for (final g in hasil.gagal) Text('• $g'),
              ],
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Download Template Excel',
            onPressed: _downloadTemplate,
          ),
          IconButton(
            icon: const Icon(Icons.upload_outlined),
            tooltip: 'Import Excel',
            onPressed: _importExcel,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah Produk',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const ProductFormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() {
                _query = value;
                _resetHalaman();
              }),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final tab in ['Semua', 'Barang', 'Produksi', 'Jasa'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tab),
                      selected: _tab == tab,
                      onSelected: (_) => setState(() {
                        _tab = tab;
                        _resetHalaman();
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text('Gagal memuat produk: $error')),
              data: (products) {
                final filtered = products.where((p) {
                  if (!p.nama.toLowerCase().contains(_query.toLowerCase())) {
                    return false;
                  }
                  return switch (_tab) {
                    'Barang' => p.jenis == JenisProduk.dagangan,
                    'Produksi' => p.jenis == JenisProduk.produksi,
                    'Jasa' => p.jenis == JenisProduk.jasa,
                    _ => true,
                  };
                }).toList();
                if (filtered.isEmpty) {
                  return const Center(child: Text('Produk tidak ditemukan.'));
                }
                final totalHalaman = hitungTotalHalaman(
                  filtered.length,
                  _perHalaman,
                );
                final halamanAktif = _halaman.clamp(1, totalHalaman);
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
                          final product = tampil[index];
                          final menipis =
                              product.jenis != JenisProduk.jasa &&
                              product.stok <= product.stokMinimum;
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: const Icon(Icons.shopping_bag_outlined),
                              title: Text(product.nama),
                              subtitle: Text(
                                '${JenisProduk.label(product.jenis)} • ${product.satuan}'
                                '${product.kode != null ? ' • ${product.kode}' : ''}',
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ProductFormPage(product: product),
                                  ),
                                );
                              },
                              // Ketuk lama: lihat kode/barcode produk.
                              onLongPress: () =>
                                  showProductBarcodeDialog(context, product),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    formatRupiah(product.hargaJual),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    product.jenis == JenisProduk.jasa
                                        ? 'Tanpa stok'
                                        : 'Stok: ${formatJumlah(product.stok)}',
                                    style: TextStyle(
                                      color: menipis
                                          ? Theme.of(context).colorScheme.error
                                          : null,
                                    ),
                                  ),
                                ],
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
                        onPageChanged: (page) =>
                            setState(() => _halaman = page),
                        perPage: _perHalaman,
                        onPerPageChanged: (value) => setState(() {
                          _perHalaman = value;
                          _resetHalaman();
                        }),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
