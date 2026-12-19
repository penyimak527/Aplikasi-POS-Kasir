import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import 'barcode_scanner_page.dart';
import 'cart.dart';
import 'kasir_provider.dart';
import 'payment_sheet.dart';

/// Kasir: cari produk (nama / kode), grid produk per kategori,
/// keranjang (tambah/kurangi/hapus), lalu bayar.
class KasirPage extends ConsumerStatefulWidget {
  const KasirPage({super.key});

  @override
  ConsumerState<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends ConsumerState<KasirPage> {
  String _query = '';
  int? _kategoriId; // null = Semua

  void _tambahKeKeranjang(Product product) {
    final ok = ref.read(cartProvider.notifier).add(product);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stok ${product.nama} tidak mencukupi.')),
      );
    }
  }

  Future<void> _scanBarcode() async {
    final kode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (context) => const BarcodeScannerPage()),
    );
    if (kode == null || kode.isEmpty || !mounted) return;
    final db = ref.read(databaseProvider);
    final product = await db.getProductByCode(kode);
    if (product == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Produk dengan kode "$kode" tidak ditemukan.')),
        );
      }
      return;
    }
    _tambahKeKeranjang(product);
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Scan barcode',
            onPressed: _scanBarcode,
          ),
        ],
      ),
      // Lebar body dibatasi eksplisit ke lebar layar. Di dalam shell
      // (IndexedStack + Offstage) halaman ini kadang di-layout dengan
      // lebar tak terbatas: Row panel keranjang lalu memberi tombol
      // Bayar lebar tak terbatas (tombol gagal di-layout, hilang dari
      // layar) dan teks ringkasan menciut jadi satu huruf per baris.
      // MediaQuery dipakai sebagai batas aman bila constraints tak
      // terbatas; bila terbatas, pakai constraints apa adanya.
      body: LayoutBuilder(
        builder: (context, constraints) {
          final lebar = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          return SizedBox(
            width: lebar,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari produk / kode...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          categoriesAsync.when(
            loading: () => const SizedBox(height: 40),
            error: (_, _) => const SizedBox.shrink(),
            data: (categories) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Semua'),
                      selected: _kategoriId == null,
                      onSelected: (_) => setState(() => _kategoriId = null),
                    ),
                  ),
                  for (final kategori in categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(kategori.nama),
                        selected: _kategoriId == kategori.id,
                        onSelected: (_) =>
                            setState(() => _kategoriId = kategori.id),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text('Gagal memuat produk: $error')),
              data: (products) {
                final query = _query.toLowerCase();
                final filtered = products.where((p) {
                  if (_kategoriId != null && p.kategoriId != _kategoriId) {
                    return false;
                  }
                  if (query.isEmpty) return true;
                  return p.nama.toLowerCase().contains(query) ||
                      (p.kode?.toLowerCase().contains(query) ?? false);
                }).toList();
                // Belum ada produk sama sekali (mis. instalasi baru yang
                // data contohnya sudah dihapus): tampilkan empty state
                // yang ramah, bukan grid kosong / crash.
                if (products.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Belum ada produk',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tambah produk di menu Produk untuk mulai '
                            'berjualan.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('Produk tidak ditemukan.'),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    // Sel sedikit lebih tinggi supaya isi kartu (ikon,
                    // nama 2 baris, harga, stok, tombol +) tidak meluber
                    // di HP layar sempit.
                    childAspectRatio: 0.62,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final product = filtered[index];
                    final habis = product.jenis != JenisProduk.jasa &&
                        product.stok <= 0;
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: habis
                            ? null
                            : () => _tambahKeKeranjang(product),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.shopping_bag_outlined,
                                size: 32,
                              ),
                              const Spacer(),
                              Text(
                                product.nama,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                formatRupiah(product.hargaJual),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                product.jenis == JenisProduk.jasa
                                    ? 'Jasa'
                                    : 'Stok: ${formatJumlah(product.stok)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: habis
                                      ? Theme.of(context).colorScheme.error
                                      : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.centerRight,
                                child: CircleAvatar(
                                  radius: 14,
                                  child: Icon(
                                    habis ? Icons.block : Icons.add,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          _KeranjangPanel(cart: cart),
        ],
      ),
    );
  },
),
    );
  }
}

/// Panel keranjang di bawah grid produk: daftar item dengan
/// input angka jumlah, hapus, total, dan tombol Bayar.
class _KeranjangPanel extends ConsumerWidget {
  const _KeranjangPanel({required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = cart.subtotal;
    return Container(
      // Lebar eksplisit: jangan biarkan panel mengukur dirinya dari
      // konten (intrinsic width) — itu yang membuat Row di bawahnya
      // menerima lebar tak terbatas dan tombol Bayar gagal di-layout.
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (cart.items.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: cart.items.length,
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return ListTile(
                    dense: true,
                    title: Text(item.product.nama),
                    subtitle: Text(
                      '${formatRupiah(item.product.hargaJual)} x '
                      '${formatJumlah(item.jumlah)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Input angka: jumlah bisa diketik langsung
                        // (lebih cepat daripada menekan + berulang kali).
                        // Batas tetap jalan: minimal 1, maksimal stok
                        // produk (jasa tanpa batas stok).
                        SizedBox(
                          width: 64,
                          child: _JumlahKeranjangField(item: item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Hapus',
                          onPressed: () => ref
                              .read(cartProvider.notifier)
                              .remove(item.product.id),
                        ),
                        SizedBox(
                          width: 72,
                          child: Text(
                            formatRupiah(item.subtotal),
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Keranjang (${cart.jumlahItem})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Total ${formatRupiah(total)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                if (cart.items.isNotEmpty)
                  TextButton(
                    onPressed: () =>
                        ref.read(cartProvider.notifier).clear(),
                    child: const Text('Kosongkan'),
                  ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: cart.isEmpty
                      ? null
                      : () => showPaymentSheet(context),
                  child: const Text('Bayar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Input angka jumlah untuk satu baris keranjang: jumlah bisa
/// diketik langsung. Validasi mengikuti aturan keranjang:
/// minimal 1, maksimal stok produk (jasa tanpa batas stok).
/// Bila yang diketik melebihi stok, jumlah diklem ke stok dan
/// muncul pesan; bila kosong / bukan angka, nilai lama dipulihkan
/// saat pengeditan selesai.
class _JumlahKeranjangField extends ConsumerStatefulWidget {
  const _JumlahKeranjangField({required this.item});

  final CartItem item;

  @override
  ConsumerState<_JumlahKeranjangField> createState() =>
      _JumlahKeranjangFieldState();
}

class _JumlahKeranjangFieldState
    extends ConsumerState<_JumlahKeranjangField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: formatJumlah(widget.item.jumlah),
    );
  }

  @override
  void didUpdateWidget(covariant _JumlahKeranjangField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final teks = formatJumlah(widget.item.jumlah);
    if (_controller.text != teks) {
      _controller.text = teks;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _komit(String teks) {
    final nilai = double.tryParse(teks.replaceAll(',', '.'));
    if (nilai == null) return;
    final produk = widget.item.product;
    var target = nilai;
    if (target < 1) target = 1;
    final tanpaBatasStok = produk.jenis == JenisProduk.jasa;
    if (!tanpaBatasStok && target > produk.stok) {
      target = produk.stok < 1 ? 1 : produk.stok;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stok ${produk.nama} tidak mencukupi.')),
      );
    }
    if (target == widget.item.jumlah) {
      // Samakan tampilan bila yang diketik melebihi batas (diklem).
      final teksKlem = formatJumlah(target);
      if (_controller.text != teksKlem) _controller.text = teksKlem;
      return;
    }
    // setJumlah di CartNotifier sudah menolak bila stok tidak cukup;
    // klem di atas membuat penolakan ini hampir tidak terjadi.
    final ok = ref.read(cartProvider.notifier).setJumlah(produk.id, target);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stok ${produk.nama} tidak mencukupi.')),
      );
      _controller.text = formatJumlah(widget.item.jumlah);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: ValueKey('jumlah_keranjang_${widget.item.product.id}'),
      controller: _controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textAlign: TextAlign.center,
      decoration: const InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        border: OutlineInputBorder(),
      ),
      onChanged: _komit,
      onEditingComplete: () {
        // Kosong / bukan angka: pulihkan nilai lama.
        if (double.tryParse(_controller.text.replaceAll(',', '.')) ==
            null) {
          _controller.text = formatJumlah(widget.item.jumlah);
        }
        FocusScope.of(context).unfocus();
      },
    );
  }
}
