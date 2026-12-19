import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';

/// Form retur pembelian: pilih barang dari pembelian ini dan jumlah
/// yang dikembalikan (tidak boleh melebihi sisa yang bisa diretur),
/// beserta alasan. Stok berkurang dan hutang berkurang bila pembelian
/// kredit (atau kas bertambah bila pembelian tunai).
class PurchaseReturnPage extends ConsumerStatefulWidget {
  const PurchaseReturnPage({super.key, required this.purchaseId});

  final int purchaseId;

  @override
  ConsumerState<PurchaseReturnPage> createState() =>
      _PurchaseReturnPageState();
}

class _PurchaseReturnPageState extends ConsumerState<PurchaseReturnPage> {
  final _alasanController = TextEditingController();
  final Map<int, double> _jumlah = {};
  final Map<int, TextEditingController> _jumlahControllers = {};
  final Map<int, String?> _jumlahError = {};
  bool _memperbaikiJumlah = false;
  bool _menyimpan = false;

  @override
  void dispose() {
    _alasanController.dispose();
    for (final controller in _jumlahControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerJumlah(int productId) {
    return _jumlahControllers.putIfAbsent(
      productId,
      () => TextEditingController(
        text: formatJumlah(_jumlah[productId] ?? 0),
      ),
    );
  }

  /// Jumlah retur diketik langsung. Nilai dibatasi sisa yang masih
  /// bisa diretur: bila melebihi, jumlah dijepit ke maksimal dan
  /// ditampilkan pesan; nilai negatif ditolak.
  void _onJumlahChanged(int productId, String teks, double sisa) {
    if (_memperbaikiJumlah) return;
    final nilai = double.tryParse(teks.replaceAll(',', '.')) ?? 0;
    if (nilai > sisa) {
      _memperbaikiJumlah = true;
      _jumlah[productId] = sisa;
      _controllerJumlah(productId).text = formatJumlah(sisa);
      _memperbaikiJumlah = false;
      setState(() {
        _jumlahError[productId] = 'Maksimal ${formatJumlah(sisa)}';
      });
    } else if (nilai < 0) {
      setState(() {
        _jumlah[productId] = 0;
        _jumlahError[productId] = 'Jumlah tidak boleh negatif.';
      });
    } else {
      setState(() {
        _jumlah[productId] = nilai;
        _jumlahError[productId] = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(databaseProvider);
    final productsAsync = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Retur Pembelian')),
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
          final products = productsAsync.valueOrNull;
          final produkById = <int, Product>{
            for (final p in products ?? []) p.id: p,
          };
          return FutureBuilder<Map<int, double>>(
            future: db.getReturnablePurchaseQuantities(widget.purchaseId),
            builder: (context, sisaSnapshot) {
              final sisa = sisaSnapshot.data ?? {};
              final totalRetur = _jumlah.entries.fold<int>(0, (sum, e) {
                final item = items
                    .where((i) => i.productId == e.key)
                    .firstOrNull;
                if (item == null) return sum;
                return sum + (item.hargaBeli * e.value).round();
              });
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Pembelian ${purchase.nomor} '
                        '(${formatRupiah(purchase.total)}). Barang yang '
                        'dikembalikan akan mengurangi stok'
                        '${purchase.metode == 'kredit' ? ' dan hutang ke supplier' : ' dan uang kembali ke kas'}'
                        '.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final item in items)
                    if ((sisa[item.productId] ?? 0) > 0)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      produkById[item.productId]?.nama ??
                                          'Produk #${item.productId}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Dibeli ${formatJumlah(item.jumlah)} • '
                                      'Masih bisa diretur '
                                      '${formatJumlah(sisa[item.productId] ?? 0)} • '
                                      '${formatRupiah(item.hargaBeli)} / pcs',
                                    ),
                                  ],
                                ),
                              ),
                              _JumlahReturField(
                                controller: _controllerJumlah(
                                  item.productId!,
                                ),
                                error: _jumlahError[item.productId],
                                maksimal: sisa[item.productId] ?? 0,
                                onChanged: (teks) => _onJumlahChanged(
                                  item.productId!,
                                  teks,
                                  sisa[item.productId] ?? 0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  if (items.every((i) => (sisa[i.productId] ?? 0) <= 0))
                    const Card(
                      child: ListTile(
                        title: Text('Semua barang sudah diretur'),
                        subtitle: Text(
                          'Tidak ada lagi barang yang bisa dikembalikan '
                          'dari pembelian ini.',
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _alasanController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Alasan Retur',
                      hintText: 'Contoh: Barang cacat / salah kirim',
                      prefixIcon: Icon(Icons.note_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Retur',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            formatRupiah(totalRetur),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _menyimpan ? null : () => _simpan(purchase),
                    child: _menyimpan
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Simpan Retur'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _simpan(Purchase purchase) async {
    final items = _jumlah.entries
        .where((e) => e.value > 0)
        .map(
          (e) => PurchaseReturnItemInput(productId: e.key, jumlah: e.value),
        )
        .toList();
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal satu barang untuk diretur.')),
      );
      return;
    }
    setState(() => _menyimpan = true);
    try {
      await ref
          .read(databaseProvider)
          .createPurchaseReturn(
            purchaseId: purchase.id,
            items: items,
            alasan: _alasanController.text.trim().isEmpty
                ? null
                : _alasanController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Retur pembelian tersimpan.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan retur: $e')),
        );
      }
    }
  }
}

/// Input angka jumlah retur: diketik langsung (bukan tombol +/−),
/// dengan batas maksimal sisa yang masih bisa diretur.
class _JumlahReturField extends StatelessWidget {
  const _JumlahReturField({
    required this.controller,
    required this.error,
    required this.maksimal,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String? error;
  final double maksimal;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Jumlah retur',
          errorText: error,
          suffixText: '/ ${formatJumlah(maksimal)}',
        ),
        onChanged: onChanged,
      ),
    );
  }
}
