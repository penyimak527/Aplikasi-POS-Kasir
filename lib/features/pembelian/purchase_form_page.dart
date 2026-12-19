import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/uang_input.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/product_picker_field.dart';

/// Satu baris item di form pembelian.
class _BarisItem {
  _BarisItem();

  int? productId;
  final jumlahController = TextEditingController();
  final hargaController = TextEditingController();

  void dispose() {
    jumlahController.dispose();
    hargaController.dispose();
  }
}

/// Form pembelian baru: pilih supplier (bisa tambah cepat bila belum
/// ada), tanggal, tambah produk + jumlah + harga beli, total otomatis,
/// metode Tunai / Kredit. Barang langsung diterima: stok bertambah,
/// dan pembelian kredit menjadi hutang supplier.
class PurchaseFormPage extends ConsumerStatefulWidget {
  const PurchaseFormPage({super.key});

  @override
  ConsumerState<PurchaseFormPage> createState() => _PurchaseFormPageState();
}

class _PurchaseFormPageState extends ConsumerState<PurchaseFormPage> {
  final _formKey = GlobalKey<FormState>();
  final List<_BarisItem> _baris = [_BarisItem()];
  int? _supplierId;
  DateTime _tanggal = DateTime.now();
  String _metode = 'tunai';
  bool _menyimpan = false;

  @override
  void dispose() {
    for (final baris in _baris) {
      baris.dispose();
    }
    super.dispose();
  }

  int _parseInt(String teks) {
    return int.tryParse(teks.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  double _parseJumlah(String teks) {
    return double.tryParse(teks.replaceAll(',', '.')) ?? 0;
  }

  int _total() {
    var total = 0;
    for (final baris in _baris) {
      total +=
          (_parseInt(baris.hargaController.text) *
                  _parseJumlah(baris.jumlahController.text))
              .round();
    }
    return total;
  }

  String _formatTanggalSingkat(DateTime tanggal) {
    return '${tanggal.day.toString().padLeft(2, '0')}/'
        '${tanggal.month.toString().padLeft(2, '0')}/${tanggal.year}';
  }

  Future<void> _tambahSupplierCepat() async {
    final namaController = TextEditingController();
    final teleponController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final nama = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supplier Baru'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: namaController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama Supplier *'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama supplier wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: teleponController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Telepon'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(namaController.text.trim());
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (nama == null || nama.isEmpty || !mounted) return;
    final id = await ref
        .read(databaseProvider)
        .insertSupplier(
          nama: nama,
          telepon: teleponController.text.trim().isEmpty
              ? null
              : teleponController.text.trim(),
        );
    setState(() => _supplierId = id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Supplier $nama ditambahkan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final suppliersAsync = ref.watch(suppliersProvider);
    final productsAsync = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Pembelian Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            suppliersAsync.when(
              loading: () => const SizedBox(
                height: 56,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => const Text('Gagal memuat supplier.'),
              data: (suppliers) => DropdownButtonFormField<int?>(
                initialValue: _supplierId,
                decoration: const InputDecoration(
                  labelText: 'Supplier',
                  prefixIcon: Icon(Icons.local_shipping_outlined),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Tanpa supplier'),
                  ),
                  for (final supplier in suppliers)
                    DropdownMenuItem<int?>(
                      value: supplier.id,
                      child: Text(supplier.nama),
                    ),
                ],
                onChanged: (value) => setState(() => _supplierId = value),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _tambahSupplierCepat,
                icon: const Icon(Icons.person_add_outlined),
                label: const Text('Tambah Supplier Baru'),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Tanggal Pembelian'),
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
            const SizedBox(height: 8),
            const Text(
              'Barang yang Dibeli',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Text('Gagal memuat produk.'),
              data: (products) {
                final beliProduk = products
                    .where((p) => p.jenis != JenisProduk.jasa)
                    .toList();
                return Column(
                  children: [
                    for (var i = 0; i < _baris.length; i++)
                      _KartuBaris(
                        key: ValueKey(_baris[i]),
                        baris: _baris[i],
                        produk: beliProduk,
                        bisaHapus: _baris.length > 1,
                        onHapus: () {
                          setState(() {
                            _baris[i].dispose();
                            _baris.removeAt(i);
                          });
                        },
                        onBerubah: () => setState(() {}),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => setState(() => _baris.add(_BarisItem())),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Barang'),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      formatRupiah(_total()),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            RadioGroup<String>(
              groupValue: _metode,
              onChanged: (value) =>
                  setState(() => _metode = value ?? 'tunai'),
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('Tunai'),
                    subtitle:
                        const Text('Dibayar sekarang, kas berkurang.'),
                    value: 'tunai',
                  ),
                  RadioListTile<String>(
                    title: const Text('Kredit'),
                    subtitle: const Text('Menjadi hutang ke supplier.'),
                    value: 'kredit',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan Pembelian'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final items = <PurchaseItemInput>[];
    for (final baris in _baris) {
      if (baris.productId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih produk di setiap baris.')),
        );
        return;
      }
      final jumlah = _parseJumlah(baris.jumlahController.text);
      if (jumlah <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jumlah harus lebih dari 0.')),
        );
        return;
      }
      items.add(
        PurchaseItemInput(
          productId: baris.productId,
          jumlah: jumlah,
          hargaBeli: _parseInt(baris.hargaController.text),
        ),
      );
    }
    setState(() => _menyimpan = true);
    try {
      await ref
          .read(databaseProvider)
          .createPurchase(
            items: items,
            metode: _metode,
            supplierId: _supplierId,
            tanggal: _tanggal,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembelian tersimpan, stok bertambah.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan pembelian: $e')),
        );
      }
    }
  }
}

class _KartuBaris extends StatelessWidget {
  const _KartuBaris({
    super.key,
    required this.baris,
    required this.produk,
    required this.bisaHapus,
    required this.onHapus,
    required this.onBerubah,
  });

  final _BarisItem baris;
  final List<Product> produk;
  final bool bisaHapus;
  final VoidCallback onHapus;
  final VoidCallback onBerubah;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ProductPickerField(
                    produk: produk,
                    initialValue: baris.productId,
                    onChanged: (value) {
                      baris.productId = value;
                      final product = produk
                          .where((p) => p.id == value)
                          .firstOrNull;
                      if (product != null &&
                          baris.hargaController.text.isEmpty) {
                        baris.hargaController.text =
                            formatRupiahPlain(product.hargaModal);
                      }
                      onBerubah();
                    },
                  ),
                ),
                if (bisaHapus)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Hapus baris',
                    onPressed: onHapus,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: baris.jumlahController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Jumlah *'),
                    onChanged: (_) => onBerubah(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: baris.hargaController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      RupiahInputFormatter(),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Harga Beli (Rp) *',
                    ),
                    onChanged: (_) => onBerubah(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
