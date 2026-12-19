import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/product_picker_field.dart';

/// Form stok masuk / stok keluar / stok opname.
/// - 'masuk': jumlah ditambahkan ke stok.
/// - 'keluar': jumlah dikurangi dari stok (tidak boleh melebihi stok).
/// - 'penyesuaian': stok diatur menjadi jumlah yang diisi (opname).
class StockAdjustPage extends ConsumerStatefulWidget {
  const StockAdjustPage({super.key, required this.jenis});

  final String jenis;

  @override
  ConsumerState<StockAdjustPage> createState() => _StockAdjustPageState();
}

class _StockAdjustPageState extends ConsumerState<StockAdjustPage> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahController = TextEditingController();
  final _alasanController = TextEditingController();
  int? _productId;
  bool _menyimpan = false;

  String get _judul => switch (widget.jenis) {
    'masuk' => 'Stok Masuk',
    'keluar' => 'Stok Keluar',
    _ => 'Stok Opname',
  };

  String get _labelJumlah => widget.jenis == 'penyesuaian'
      ? 'Stok Baru *'
      : 'Jumlah *';

  String get _hintAlasan => switch (widget.jenis) {
    'masuk' => 'Contoh: Barang datang dari supplier',
    'keluar' => 'Contoh: Barang rusak / hilang',
    _ => 'Contoh: Hasil opname',
  };

  double _parseJumlah(String teks) {
    return double.tryParse(teks.replaceAll(',', '.')) ?? 0;
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _alasanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(_judul)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            productsAsync.when(
              loading: () => const SizedBox(
                height: 56,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => const Text('Gagal memuat produk.'),
              data: (products) {
                final stokProduk = products
                    .where((p) => p.jenis != JenisProduk.jasa)
                    .toList();
                final dipilih = _productId == null
                    ? null
                    : stokProduk
                          .where((p) => p.id == _productId)
                          .firstOrNull;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductPickerField(
                      produk: stokProduk,
                      initialValue: _productId,
                      onChanged: (value) =>
                          setState(() => _productId = value),
                      validator: (value) {
                        if (value == null) return 'Pilih produk dulu.';
                        return null;
                      },
                    ),
                    if (dipilih != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Stok saat ini: ${formatJumlah(dipilih.stok)} '
                        '${dipilih.satuan} • Stok minimum: '
                        '${formatJumlah(dipilih.stokMinimum)} '
                        '${dipilih.satuan}',
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _jumlahController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: _labelJumlah,
                prefixIcon: const Icon(Icons.numbers_outlined),
              ),
              validator: (value) {
                final jumlah = _parseJumlah(value ?? '');
                if (widget.jenis == 'penyesuaian') {
                  if (jumlah < 0) return 'Stok baru tidak boleh negatif.';
                  return null;
                }
                if (jumlah <= 0) return 'Jumlah harus lebih dari 0.';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _alasanController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Alasan / Catatan',
                hintText: _hintAlasan,
                prefixIcon: const Icon(Icons.note_outlined),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      await ref
          .read(databaseProvider)
          .adjustStock(
            productId: _productId!,
            jumlah: _parseJumlah(_jumlahController.text),
            jenis: widget.jenis,
            catatan: _alasanController.text.trim().isEmpty
                ? null
                : _alasanController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stok berhasil diperbarui.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    }
  }
}
