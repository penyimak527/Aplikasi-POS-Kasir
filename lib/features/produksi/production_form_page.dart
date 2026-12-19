import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/uang_input.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/product_picker_field.dart';

/// Form produksi baru: pilih produk buatan sendiri, jumlah, total
/// biaya (opsional), tanggal produksi, dan tanggal kedaluwarsa
/// (opsional, dicatat di riwayat produksi saja tanpa peringatan).
/// Stok produk jadi bertambah; bila biaya diisi, harga modal =
/// total biaya / jumlah. Bahan baku tidak dikurangi di tahap ini.
class ProductionFormPage extends ConsumerStatefulWidget {
  const ProductionFormPage({super.key});

  @override
  ConsumerState<ProductionFormPage> createState() =>
      _ProductionFormPageState();
}

class _ProductionFormPageState extends ConsumerState<ProductionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahController = TextEditingController();
  final _biayaController = TextEditingController();
  int? _productId;
  DateTime _tanggal = DateTime.now();
  DateTime? _kedaluwarsa;
  bool _menyimpan = false;

  @override
  void dispose() {
    _jumlahController.dispose();
    _biayaController.dispose();
    super.dispose();
  }

  int _parseInt(String teks) {
    return int.tryParse(teks.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  double _parseJumlah(String teks) {
    return double.tryParse(teks.replaceAll(',', '.')) ?? 0;
  }

  String _formatTanggalSingkat(DateTime tanggal) {
    return '${tanggal.day.toString().padLeft(2, '0')}/'
        '${tanggal.month.toString().padLeft(2, '0')}/${tanggal.year}';
  }

  Future<void> _pilihTanggalKedaluarsa() async {
    final sekarang = DateTime.now();
    final dipilih = await showDatePicker(
      context: context,
      initialDate:
          _kedaluwarsa ?? sekarang.add(const Duration(days: 30)),
      firstDate: DateTime(sekarang.year, sekarang.month, sekarang.day),
      lastDate: DateTime(sekarang.year + 5, sekarang.month, sekarang.day),
    );
    if (dipilih != null) {
      setState(() => _kedaluwarsa = dipilih);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final jumlah = _parseJumlah(_jumlahController.text);
    final biaya = _parseInt(_biayaController.text);
    final modalPerkiraan = jumlah > 0 && biaya > 0
        ? (biaya / jumlah).round()
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Produksi Baru')),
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
                final produksi = products
                    .where((p) => p.jenis == JenisProduk.produksi)
                    .toList();
                if (produksi.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Belum ada Produk Buatan Sendiri. Tambahkan dulu '
                        'di menu Produk dengan jenis "Produk Buatan Sendiri".',
                      ),
                    ),
                  );
                }
                return ProductPickerField(
                  produk: produksi,
                  initialValue: _productId,
                  onChanged: (value) => setState(() => _productId = value),
                  validator: (value) {
                    if (value == null) return 'Pilih produk dulu.';
                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _jumlahController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Jumlah Hasil Produksi *',
                prefixIcon: Icon(Icons.numbers_outlined),
              ),
              onChanged: (_) => setState(() {}),
              validator: (value) {
                if (_parseJumlah(value ?? '') <= 0) {
                  return 'Jumlah harus lebih dari 0.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _biayaController,
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Total Biaya (Rp)',
                hintText: 'Opsional, contoh: biaya bahan',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              onChanged: (_) => setState(() {}),
              validator: (value) {
                if (_parseInt(value ?? '') < 0) {
                  return 'Total biaya tidak boleh negatif.';
                }
                return null;
              },
            ),
            if (modalPerkiraan != null) ...[
              const SizedBox(height: 8),
              Text(
                'Perkiraan harga modal: ${formatRupiah(modalPerkiraan)} / pcs',
              ),
            ],
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Tanggal Produksi'),
              subtitle: Text(_formatTanggalSingkat(_tanggal)),
              trailing: TextButton(
                onPressed: () async {
                  final dipilih = await showDatePicker(
                    context: context,
                    initialDate: _tanggal,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (dipilih != null) {
                    setState(() => _tanggal = dipilih);
                  }
                },
                child: const Text('Ubah'),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('Tanggal Kedaluwarsa (opsional)'),
              subtitle: Text(
                _kedaluwarsa == null
                    ? 'Tidak ada tanggal kedaluwarsa'
                    : _formatTanggalSingkat(_kedaluwarsa!),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_kedaluwarsa != null)
                    TextButton(
                      onPressed: () =>
                          setState(() => _kedaluwarsa = null),
                      child: const Text('Hapus'),
                    ),
                  TextButton(
                    onPressed: _pilihTanggalKedaluarsa,
                    child: const Text('Pilih'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Stok produk jadi akan bertambah sesuai jumlah produksi. '
                  'Bahan baku tidak dikurangi di tahap ini. Tanggal '
                  'kedaluwarsa hanya dicatat di riwayat produksi, tanpa '
                  'peringatan kedaluwarsa.',
                ),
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
                  : const Text('Simpan Produksi'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_productId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih produk dulu.')),
      );
      return;
    }
    setState(() => _menyimpan = true);
    try {
      await ref
          .read(databaseProvider)
          .createProduction(
            productId: _productId!,
            jumlah: _parseJumlah(_jumlahController.text),
            tanggal: _tanggal,
            totalBiaya: _biayaController.text.trim().isEmpty
                ? null
                : _parseInt(_biayaController.text),
            kedaluwarsa: _kedaluwarsa,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produksi tersimpan, stok produk bertambah.'),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan produksi: $e')),
        );
      }
    }
  }
}
