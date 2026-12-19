import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Format angka Rupiah tanpa simbol "Rp", dengan pemisah ribuan.
/// Contoh: 100000 -> "100.000"; 0 -> "0".
String formatRupiahPlain(int nominal) {
  return NumberFormat.decimalPattern('id_ID').format(nominal);
}

/// Ambil nilai integer dari teks apa pun yang mungkin mengandung
/// pemisah ribuan, spasi, atau "Rp". Contoh: "100.000" -> 100000.
int parseRupiahInput(String teks) {
  return int.tryParse(teks.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
}

/// [TextInputFormatter] untuk kolom nominal Rupiah: angka yang diketik
/// langsung tampil dengan pemisah ribuan (100000 -> "100.000").
///
/// Dipakai bersama [TextInputType.number]. Kursor selalu diletakkan di
/// akhir teks karena pengguna mengetik nominal dari kiri ke kanan;
/// ini cukup untuk kolom uang (bukan editor teks umum).
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final angka = parseRupiahInput(newValue.text);
    if (newValue.text.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final teks = formatRupiahPlain(angka);
    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}
