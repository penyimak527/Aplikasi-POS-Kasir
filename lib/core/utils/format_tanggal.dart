/// Format tanggal + jam Indonesia tanpa perlu inisialisasi locale.
/// Contoh: 20/11/2026 17.00
String formatTanggalWaktu(DateTime tanggal) {
  final hari = tanggal.day.toString().padLeft(2, '0');
  final bulan = tanggal.month.toString().padLeft(2, '0');
  final jam = tanggal.hour.toString().padLeft(2, '0');
  final menit = tanggal.minute.toString().padLeft(2, '0');
  return '$hari/$bulan/${tanggal.year} $jam.$menit';
}

/// Apakah [tanggal] jatuh pada hari yang sama dengan hari ini.
bool isHariIni(DateTime tanggal) {
  final now = DateTime.now();
  return tanggal.year == now.year &&
      tanggal.month == now.month &&
      tanggal.day == now.day;
}
