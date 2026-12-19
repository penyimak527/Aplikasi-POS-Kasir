import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/uang_input.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../kasir/barcode_scanner_page.dart';

/// Pilihan satuan bawaan. "Lainnya" membuka kolom isian bebas.
const _satuanPilihan = [
  'Pcs',
  'Pack',
  'Box',
  'Kg',
  'Gram',
  'Liter',
  'Meter',
  'Lembar',
  'Porsi',
];

/// Form tambah / edit produk.
/// Wajib: Nama, Jenis, Satuan, Harga Jual. Jasa tanpa stok.
/// Foto belum didukung di Tahap 3 — ditampilkan sebagai placeholder
/// yang jelas, bukan seolah-olah berfungsi.
class ProductFormPage extends ConsumerStatefulWidget {
  const ProductFormPage({super.key, this.product});

  /// null = tambah baru; terisi = edit produk tersebut.
  final Product? product;

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _hargaModalController;
  late final TextEditingController _hargaJualController;
  late final TextEditingController _stokMinimumController;
  late final TextEditingController _kodeController;
  late final TextEditingController _satuanLainController;
  late String _jenis;
  late String _satuan;
  int? _kategoriId;
  late bool _aktif;
  bool _menyimpan = false;

  bool get _isJasa => _jenis == JenisProduk.jasa;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _namaController = TextEditingController(text: p?.nama ?? '');
    _hargaModalController = TextEditingController(
      text: p == null ? '' : formatRupiahPlain(p.hargaModal),
    );
    _hargaJualController = TextEditingController(
      text: p == null ? '' : formatRupiahPlain(p.hargaJual),
    );
    _stokMinimumController = TextEditingController(
      text: p == null ? '' : _tampilStok(p.stokMinimum),
    );
    _kodeController = TextEditingController(text: p?.kode ?? '');
    _jenis = p?.jenis ?? JenisProduk.dagangan;
    _satuan = p?.satuan ?? 'Pcs';
    _satuanLainController = TextEditingController(
      text: _satuanPilihan.contains(_satuan) ? '' : _satuan,
    );
    _kategoriId = p?.kategoriId;
    _aktif = p?.aktif ?? true;
  }

  static String _tampilStok(double stok) {
    return stok == stok.truncateToDouble() ? stok.toInt().toString() : '$stok';
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaModalController.dispose();
    _hargaJualController.dispose();
    _stokMinimumController.dispose();
    _kodeController.dispose();
    _satuanLainController.dispose();
    super.dispose();
  }

  int _parseInt(String teks) => parseRupiahInput(teks);

  /// Scan barcode dengan kamera (halaman yang sama seperti di Kasir)
  /// dan isi kolom Kode/Barcode dengan hasilnya. Scan hanya membaca
  /// angka kodenya — tidak ada foto yang disimpan.
  Future<void> _scanKode() async {
    final kode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (context) => const BarcodeScannerPage()),
    );
    if (kode == null || kode.isEmpty || !mounted) return;
    setState(() => _kodeController.text = kode);
  }

  double _parseDouble(String teks) {
    return double.tryParse(teks.replaceAll(',', '.')) ?? 0;
  }

  String _satuanFinal() {
    if (_satuan == 'Lainnya') return _satuanLainController.text.trim();
    return _satuan;
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    final categoriesAsync = ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namaController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Produk *',
                hintText: 'Contoh: Roti Coklat',
                prefixIcon: Icon(Icons.shopping_bag_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama produk wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _jenis,
              decoration: const InputDecoration(
                labelText: 'Jenis Produk *',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: const [
                DropdownMenuItem(
                  value: JenisProduk.dagangan,
                  child: Text('Barang Dagangan'),
                ),
                DropdownMenuItem(
                  value: JenisProduk.produksi,
                  child: Text('Produk Buatan Sendiri'),
                ),
                DropdownMenuItem(
                  value: JenisProduk.jasa,
                  child: Text('Jasa'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _jenis = value);
              },
            ),
            const SizedBox(height: 12),
            categoriesAsync.when(
              loading: () => const SizedBox(
                height: 56,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => const SizedBox.shrink(),
              data: (categories) {
                if (categories.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Belum ada kategori. Produk bisa disimpan tanpa '
                        'kategori, atau tambahkan kategori dulu.',
                      ),
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: _tambahKategoriCepat,
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Kategori'),
                      ),
                    ],
                  );
                }
                return DropdownButtonFormField<int?>(
                  initialValue: _kategoriId,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.label_outline),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Tanpa kategori'),
                    ),
                    for (final kategori in categories)
                      DropdownMenuItem<int?>(
                        value: kategori.id,
                        child: Text(kategori.nama),
                      ),
                  ],
                  onChanged: (value) => setState(() => _kategoriId = value),
                );
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _satuanPilihan.contains(_satuan) ? _satuan : 'Lainnya',
              decoration: const InputDecoration(
                labelText: 'Satuan *',
                prefixIcon: Icon(Icons.straighten_outlined),
              ),
              items: [
                for (final satuan in _satuanPilihan)
                  DropdownMenuItem(value: satuan, child: Text(satuan)),
                const DropdownMenuItem(
                  value: 'Lainnya',
                  child: Text('Lainnya...'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _satuan = value);
              },
              validator: (_) {
                if (_satuanFinal().isEmpty) return 'Satuan wajib diisi.';
                return null;
              },
            ),
            if (_satuan == 'Lainnya') ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _satuanLainController,
                decoration: const InputDecoration(
                  labelText: 'Satuan lainnya *',
                  hintText: 'Contoh: Lusin',
                ),
                validator: (value) {
                  if (_satuan == 'Lainnya' &&
                      (value == null || value.trim().isEmpty)) {
                    return 'Satuan wajib diisi.';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _hargaJualController,
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Harga Jual (Rp) *',
                prefixIcon: Icon(Icons.sell_outlined),
              ),
              validator: (value) {
                if (_parseInt(value ?? '') <= 0) {
                  return 'Harga jual wajib diisi dan lebih dari 0.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _hargaModalController,
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Harga Modal (Rp)',
                prefixIcon: Icon(Icons.shopping_cart_outlined),
              ),
              validator: (value) {
                if (_parseInt(value ?? '') < 0) {
                  return 'Harga modal tidak boleh negatif.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            if (!_isJasa) ...[
              // Stok hanya tampil (readonly): stok masuk hanya lewat
              // Pembelian, Stok Opname, atau Produksi — tidak diisi
              // dari form ini. Produk baru mulai dari stok 0.
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.inventory_2_outlined),
                title: const Text('Stok saat ini'),
                subtitle: Text(
                  isEdit
                      ? '${_tampilStok(widget.product!.stok)} '
                            '${widget.product!.satuan}'
                      : '0 (produk baru mulai dari stok 0)',
                ),
              ),
              const Text(
                'Stok hanya berubah lewat Pembelian, Stok Opname, '
                'atau Produksi.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stokMinimumController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Stok Minimum (peringatan menipis)',
                  prefixIcon: Icon(Icons.warning_amber_outlined),
                ),
              ),
              const SizedBox(height: 12),
            ] else
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Jasa tidak memakai stok: stok tidak diisi dan tidak '
                    'berkurang saat dijual.',
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _kodeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Kode / Barcode',
                      hintText: 'Opsional, untuk scan di Kasir',
                      prefixIcon: Icon(Icons.barcode_reader),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: IconButton.outlined(
                    icon: const Icon(Icons.qr_code_scanner),
                    tooltip: 'Scan barcode',
                    onPressed: _scanKode,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.image_outlined, size: 40),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Foto produk belum tersedia di Tahap 3. '
                      'Produk tampil dengan ikon bawaan.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Produk aktif'),
              subtitle: const Text(
                'Produk nonaktif tidak tampil di Kasir dan daftar Produk.',
              ),
              value: _aktif,
              onChanged: (value) => setState(() => _aktif = value),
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
                  : Text(isEdit ? 'Simpan Perubahan' : 'Simpan Produk'),
            ),
            if (isEdit) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: _menyimpan ? null : _nonaktifkan,
                child: const Text('Nonaktifkan Produk'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: _menyimpan ? null : _hapusProduk,
                child: const Text('Hapus Produk'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    final db = ref.read(databaseProvider);
    try {
      if (widget.product == null) {
        await db.insertProduct(
          ProductsCompanion.insert(
            nama: _namaController.text.trim(),
            kode: Value(
              _kodeController.text.trim().isEmpty
                  ? null
                  : _kodeController.text.trim(),
            ),
            kategoriId: Value(_kategoriId),
            jenis: Value(_jenis),
            satuan: Value(_satuanFinal()),
            hargaModal: Value(_parseInt(_hargaModalController.text)),
            hargaJual: _parseInt(_hargaJualController.text),
            // Stok TIDAK ditulis dari form: produk baru mulai dari 0
            // (default database); stok masuk lewat Pembelian,
            // Stok Opname, atau Produksi.
            stokMinimum: Value(_parseDouble(_stokMinimumController.text)),
            aktif: Value(_aktif),
          ),
        );
      } else {
        await db.updateProduct(
          widget.product!.id,
          ProductsCompanion(
            nama: Value(_namaController.text.trim()),
            kode: Value(
              _kodeController.text.trim().isEmpty
                  ? null
                  : _kodeController.text.trim(),
            ),
            kategoriId: Value(_kategoriId),
            jenis: Value(_jenis),
            satuan: Value(_satuanFinal()),
            hargaModal: Value(_parseInt(_hargaModalController.text)),
            hargaJual: Value(_parseInt(_hargaJualController.text)),
            // Stok TIDAK ditulis dari form: simpan tidak mengubah stok.
            stokMinimum: Value(_parseDouble(_stokMinimumController.text)),
            aktif: Value(_aktif),
          ),
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk tersimpan.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan produk: $e')),
        );
      }
    }
  }

  /// Tambah kategori cepat dari form, dipakai saat belum ada
  /// kategori sama sekali (mis. instalasi baru tanpa data contoh).
  Future<void> _tambahKategoriCepat() async {
    final namaController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final nama = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kategori Baru'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: namaController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama Kategori *',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Nama kategori wajib diisi.';
              }
              return null;
            },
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
    final db = ref.read(databaseProvider);
    final id = await db
        .into(db.categories)
        .insert(CategoriesCompanion.insert(nama: nama));
    if (mounted) {
      setState(() => _kategoriId = id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kategori $nama ditambahkan.')),
      );
    }
  }

  Future<void> _hapusProduk() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text(
          '${widget.product!.nama} akan dihapus dari daftar produk. '
          'Riwayat transaksi yang sudah ada (penjualan, pembelian, '
          'retur, dan lainnya) tetap tersimpan dengan nama produk ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    try {
      await ref.read(databaseProvider).deleteProduct(widget.product!.id);
    } on StateError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
      return;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus produk: $e')),
        );
      }
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk dihapus.')),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _nonaktifkan() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nonaktifkan produk?'),
        content: Text(
          '${widget.product!.nama} tidak akan tampil lagi di Kasir. '
          'Riwayat penjualan yang sudah ada tetap tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Nonaktifkan'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    await ref.read(databaseProvider).deactivateProduct(widget.product!.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk dinonaktifkan.')),
      );
      Navigator.of(context).pop();
    }
  }
}
