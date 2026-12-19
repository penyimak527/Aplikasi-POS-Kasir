import 'package:flutter/material.dart';

import '../../core/utils/format_rupiah.dart';
import '../../data/database/app_database.dart';

/// Pemilih produk bersama: menampilkan 5 produk pertama saja, plus
/// kolom "Cari produk" yang memfilter daftar saat diketik.
///
/// Dipakai di form Stok, Pembelian, dan Produksi supaya daftar tidak
/// menampilkan semua produk sekaligus. Perilaku:
/// - pencarian kosong -> 5 produk pertama;
/// - ketik pencarian -> daftar terfilter (nama atau kode/barcode),
///   tetap dibatasi 5 hasil;
/// - ketuk produk -> terpilih (ditandai centang + teks "Dipilih: ...")
///   dan [onChanged] dipanggil dengan id-nya.
class ProductPickerField extends FormField<int> {
  ProductPickerField({
    super.key,
    required List<Product> produk,
    super.initialValue,
    required ValueChanged<int?> onChanged,
    String labelText = 'Produk *',
    super.validator,
  }) : super(
         builder: (fieldState) {
           return _ProductPickerBody(
             state: fieldState,
             produk: produk,
             onChanged: onChanged,
             labelText: labelText,
           );
         },
       );
}

class _ProductPickerBody extends StatefulWidget {
  const _ProductPickerBody({
    required this.state,
    required this.produk,
    required this.onChanged,
    required this.labelText,
  });

  final FormFieldState<int> state;
  final List<Product> produk;
  final ValueChanged<int?> onChanged;
  final String labelText;

  @override
  State<_ProductPickerBody> createState() => _ProductPickerBodyState();
}

class _ProductPickerBodyState extends State<_ProductPickerBody> {
  final _cariController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  /// Hasil filter pencarian, dibatasi 5 produk pertama.
  List<Product> get _tampil {
    final query = _query.trim().toLowerCase();
    final cocok = query.isEmpty
        ? widget.produk
        : widget.produk.where((p) {
            final nama = p.nama.toLowerCase();
            final kode = (p.kode ?? '').toLowerCase();
            return nama.contains(query) || kode.contains(query);
          }).toList();
    return cocok.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final dipilih = widget.state.value == null
        ? null
        : widget.produk
              .where((p) => p.id == widget.state.value)
              .firstOrNull;
    final tampil = _tampil;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.labelText,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _cariController,
          decoration: const InputDecoration(
            labelText: 'Cari produk',
            hintText: 'Ketik nama produk',
            prefixIcon: Icon(Icons.search_outlined),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        if (dipilih != null) ...[
          const SizedBox(height: 8),
          Text(
            'Dipilih: ${dipilih.nama} '
            '(stok: ${formatJumlah(dipilih.stok)} ${dipilih.satuan})',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
        const SizedBox(height: 4),
        if (widget.produk.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Belum ada produk.'),
          )
        else if (tampil.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Tidak ada produk yang cocok dengan pencarian.'),
          )
        else
          for (final product in tampil)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(product.nama),
              subtitle: Text(
                'Stok: ${formatJumlah(product.stok)} ${product.satuan}',
              ),
              trailing: widget.state.value == product.id
                  ? Icon(
                      Icons.check_circle,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : const Icon(Icons.radio_button_unchecked_outlined),
              onTap: () {
                widget.state.didChange(product.id);
                widget.onChanged(product.id);
              },
            ),
        if (widget.state.hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              widget.state.errorText!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}
