import 'package:intl/intl.dart';

/// Format nominal Rupiah (integer, tanpa desimal).
/// Contoh: 3560000 -> "Rp 3.560.000"
String formatRupiah(int nominal) {
  final format = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return format.format(nominal);
}

/// Format jumlah stok: hilangkan ,0 untuk bilangan bulat.
String formatJumlah(double jumlah) {
  if (jumlah == jumlah.truncateToDouble()) {
    return jumlah.toInt().toString();
  }
  return jumlah.toString();
}
