import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/format_tanggal.dart';
import '../../data/database/app_database.dart';

/// Label metode pembayaran yang tampil di UI dan struk.
String labelMetode(String metode) {
  return switch (metode) {
    'tunai' => 'Tunai',
    'transfer' => 'Transfer',
    'qris' => 'QRIS',
    'kredit' => 'Kredit',
    _ => metode,
  };
}

/// Susun teks struk sederhana dari satu penjualan.
/// Dipakai untuk tampilan struk dan untuk dibagikan sebagai teks.
String buildReceiptText({
  required String tokoNama,
  required Sale sale,
  required List<SaleItem> items,
  String? pelangganNama,
  String? tokoAlamat,
  String? tokoTelepon,
}) {
  final buffer = StringBuffer();
  buffer.writeln(tokoNama);
  if (tokoAlamat != null && tokoAlamat.isNotEmpty) {
    buffer.writeln(tokoAlamat);
  }
  if (tokoTelepon != null && tokoTelepon.isNotEmpty) {
    buffer.writeln('Telp: $tokoTelepon');
  }
  buffer.writeln(sale.nomor);
  buffer.writeln(formatTanggalWaktu(sale.tanggal));
  if (pelangganNama != null && pelangganNama.isNotEmpty) {
    buffer.writeln('Pelanggan: $pelangganNama');
  }
  buffer.writeln('--------------------------------');
  for (final item in items) {
    buffer.writeln(
      '${item.namaSnapshot} x${formatJumlah(item.jumlah)}',
    );
    buffer.writeln(
      '  ${formatRupiah(item.hargaSnapshot)} = ${formatRupiah(item.subtotal)}',
    );
  }
  buffer.writeln('--------------------------------');
  buffer.writeln('Subtotal: ${formatRupiah(sale.subtotal)}');
  if (sale.diskon > 0) {
    buffer.writeln('Diskon: -${formatRupiah(sale.diskon)}');
  }
  buffer.writeln('Total: ${formatRupiah(sale.total)}');
  buffer.writeln('Bayar (${labelMetode(sale.metode)}): '
      '${formatRupiah(sale.uangDiterima ?? sale.total)}');
  if (sale.metode == 'tunai' && sale.kembalian != null) {
    buffer.writeln('Kembalian: ${formatRupiah(sale.kembalian!)}');
  }
  if (sale.status == 'batal') {
    buffer.writeln('STATUS: BATAL');
  }
  buffer.writeln('Terima kasih sudah berbelanja!');
  return buffer.toString();
}

/// Bagikan struk sebagai teks lewat aplikasi lain (WhatsApp, dll).
/// Bila berbagi gagal (misalnya di emulator tanpa aplikasi berbagi),
/// teks disalin ke clipboard sebagai cadangan.
Future<void> bagikanStruk(String teksStruk) async {
  try {
    await SharePlus.instance.share(ShareParams(text: teksStruk));
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: teksStruk));
    rethrow;
  }
}

/// Dialog pratinjau struk untuk pencetakan (Tahap 6).
///
/// Pencetakan nyata via printer Bluetooth/thermal BELUM tersedia:
/// tidak ada pustaka printer thermal yang terpasang dan belum bisa
/// diuji di VM. Tombol "Cetak Struk" menampilkan pratinjau struk
/// dan pesan jujur ini, bukan klaim cetak berhasil. Pengaturan
/// printer (nama, ukuran kertas, header toko) disimpan di
/// Pengaturan dan dipakai di pratinjau ini.
Future<void> showPrintPreviewDialog(
  BuildContext context, {
  required String teksStruk,
  required String ukuranKertas,
  required String namaPrinter,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Pratinjau Struk'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Printer: $namaPrinter'),
            Text('Ukuran kertas: $ukuranKertas'),
            const Divider(),
            SelectableText(teksStruk, style: const TextStyle(fontSize: 13)),
            const Divider(),
            const Text(
              'Pencetakan Bluetooth/thermal belum tersedia di perangkat '
              'ini. Struk di atas adalah pratinjau sesuai pengaturan '
              'printer; untuk mencetak, bagikan struk sebagai teks atau '
              'gunakan printer yang mendukung berbagi file.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Pencetakan Bluetooth belum tersedia di perangkat ini. '
                  'Struk bisa dibagikan sebagai teks.',
                ),
              ),
            );
          },
          child: const Text('Cetak Struk'),
        ),
      ],
    ),
  );
}

/// Dialog struk: menampilkan teks struk dengan tombol Bagikan dan Salin.
Future<void> showReceiptDialog(
  BuildContext context, {
  required String tokoNama,
  required Sale sale,
  required List<SaleItem> items,
  String? pelangganNama,
  String ukuranKertas = '80mm',
  String namaPrinter = 'Belum diatur',
  String? tokoAlamat,
  String? tokoTelepon,
}) {
  final teks = buildReceiptText(
    tokoNama: tokoNama,
    sale: sale,
    items: items,
    pelangganNama: pelangganNama,
    tokoAlamat: tokoAlamat,
    tokoTelepon: tokoTelepon,
  );
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Struk'),
      content: SingleChildScrollView(
        child: SelectableText(teks, style: const TextStyle(fontSize: 14)),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: teks));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Struk disalin.')),
              );
            }
          },
          child: const Text('Salin'),
        ),
        TextButton(
          onPressed: () => showPrintPreviewDialog(
            context,
            teksStruk: teks,
            ukuranKertas: ukuranKertas,
            namaPrinter: namaPrinter,
          ),
          child: const Text('Cetak'),
        ),
        TextButton(
          onPressed: () async {
            try {
              await bagikanStruk(teks);
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Berbagi gagal, struk disalin ke clipboard.'),
                  ),
                );
              }
            }
          },
          child: const Text('Bagikan'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}
