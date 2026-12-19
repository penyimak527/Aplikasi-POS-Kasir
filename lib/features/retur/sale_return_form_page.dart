import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';

/// Form retur penjualan dari detail transaksi: pilih barang dan
/// jumlah (dibatasi sisa yang masih bisa diretur), kondisi tiap
/// barang (Layak Jual / Rusak), dan alasan. Barang layak jual kembali
/// ke stok; barang rusak hanya tercatat di retur.
class SaleReturnFormPage extends ConsumerStatefulWidget {
  const SaleReturnFormPage({super.key, required this.saleId});

  final int saleId;

  @override
  ConsumerState<SaleReturnFormPage> createState() =>
      _SaleReturnFormPageState();
}

class _SaleReturnFormPageState extends ConsumerState<SaleReturnFormPage> {
  final _alasanController = TextEditingController();
  final Map<int, double> _jumlah = {};
  final Map<int, bool> _layakJual = {};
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
    return Scaffold(
      appBar: AppBar(title: const Text('Retur Penjualan')),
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
          return FutureBuilder<Map<int, double>>(
            future: db.getReturnableQuantities(widget.saleId),
            builder: (context, sisaSnapshot) {
              final sisa = sisaSnapshot.data ?? {};
              final totalRetur = _jumlah.entries.fold<int>(0, (sum, e) {
                final item = items
                    .where((i) => i.productId == e.key)
                    .firstOrNull;
                if (item == null) return sum;
                return sum + (item.hargaSnapshot * e.value).round();
              });
              final adaYangBisaDiretur = items.any(
                (i) => (sisa[i.productId] ?? 0) > 0,
              );
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Penjualan ${sale.nomor} (${formatRupiah(sale.total)}). '
                        'Barang layak jual kembali ke stok; barang rusak '
                        'tidak kembali ke stok, hanya tercatat di retur.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!adaYangBisaDiretur)
                    const Card(
                      child: ListTile(
                        title: Text('Semua barang sudah diretur'),
                        subtitle: Text(
                          'Tidak ada lagi barang yang bisa dikembalikan '
                          'dari penjualan ini.',
                        ),
                      ),
                    ),
                  for (final item in items)
                    if ((sisa[item.productId] ?? 0) > 0)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.namaSnapshot,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${formatRupiah(item.hargaSnapshot)} x '
                                          '${formatJumlah(item.jumlah)} • '
                                          'Masih bisa diretur '
                                          '${formatJumlah(sisa[item.productId] ?? 0)}',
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
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Text('Kondisi: '),
                                  ChoiceChip(
                                    label: const Text('Layak Jual'),
                                    selected:
                                        _layakJual[item.productId!] ?? true,
                                    onSelected: (_) => setState(() {
                                      _layakJual[item.productId!] = true;
                                    }),
                                  ),
                                  const SizedBox(width: 8),
                                  ChoiceChip(
                                    label: const Text('Rusak'),
                                    selected:
                                        !(_layakJual[item.productId!] ?? true),
                                    onSelected: (_) => setState(() {
                                      _layakJual[item.productId!] = false;
                                    }),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _alasanController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Alasan Retur',
                      hintText: 'Contoh: Barang cacat / salah ukuran',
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
                    onPressed: _menyimpan ? null : () => _simpan(sale),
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

  Future<void> _simpan(Sale sale) async {
    final items = _jumlah.entries
        .where((e) => e.value > 0)
        .map(
          (e) => ReturnItemInput(
            productId: e.key,
            jumlah: e.value,
            layakJual: _layakJual[e.key] ?? true,
          ),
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
          .createSaleReturn(
            saleId: sale.id,
            items: items,
            alasan: _alasanController.text.trim().isEmpty
                ? null
                : _alasanController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Retur tersimpan.')),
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
