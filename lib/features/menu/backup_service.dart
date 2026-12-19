import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Tahap 6 — Backup & Restore database.
///
/// File database SQLite aplikasi (Drift) berada di folder dokumen
/// aplikasi dengan nama `pos_kasir.sqlite`. Backup menyalin file
/// itu ke folder Unduhan (bila tersedia) atau folder dokumen, lalu
/// dibagikan lewat share_plus dari halaman Pengaturan.
///
/// Restore: pilih file `.db`/`.sqlite` lewat file picker, tutup
/// database dulu, timpa file database dengan file pilihan, lalu
/// tutup dan buka lagi aplikasi. Restore tidak diuji penuh di VM
/// (butuh restart aplikasi); lihat README.

/// Nama file backup, misalnya `pos-kasir-backup-20261120-103000.db`.
String namaFileBackup({DateTime? sekarang}) {
  final now = sekarang ?? DateTime.now();
  String dua(int n) => n.toString().padLeft(2, '0');
  return 'pos-kasir-backup-${now.year}${dua(now.month)}${dua(now.day)}'
      '-${dua(now.hour)}${dua(now.minute)}${dua(now.second)}.db';
}

/// Cari file database aplikasi di folder dokumen. Mengembalikan
/// null bila tidak ditemukan.
Future<File?> cariFileDatabase() async {
  final dir = await getApplicationDocumentsDirectory();
  return cariFileDatabaseDi(dir);
}

/// Versi murni dari [cariFileDatabase] yang bisa diuji: cari file
/// database di [dir] tanpa memanggil path_provider.
File? cariFileDatabaseDi(Directory dir) {
  if (!dir.existsSync()) return null;
  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.sqlite') || f.path.endsWith('.db'))
      .toList();
  if (files.isEmpty) return null;
  // Utamakan file database POS KASIR.
  for (final file in files) {
    if (file.path.contains('pos_kasir')) return file;
  }
  return files.first;
}

/// Salin [sumber] ke [tujuan] dengan nama backup. Mengembalikan
/// file hasil salinan. Fungsi murni (bisa diuji di VM).
Future<File> salinBackup(
  File sumber,
  Directory tujuan, {
  DateTime? sekarang,
}) async {
  if (!await sumber.exists()) {
    throw StateError('File database tidak ditemukan: ${sumber.path}.');
  }
  if (!await tujuan.exists()) {
    await tujuan.create(recursive: true);
  }
  final hasil = File('${tujuan.path}/${namaFileBackup(sekarang: sekarang)}');
  return sumber.copy(hasil.path);
}

/// Buat backup database: salin file database ke folder Unduhan
/// (bila tersedia di perangkat) atau folder dokumen aplikasi.
/// Mengembalikan file backup yang terbentuk.
Future<File> buatBackup() async {
  final sumber = await cariFileDatabase();
  if (sumber == null) {
    throw StateError('File database tidak ditemukan.');
  }
  final unduhan = await getDownloadsDirectory();
  final tujuan = unduhan ?? await getApplicationDocumentsDirectory();
  return salinBackup(sumber, tujuan);
}

/// Timpa file database [tujuan] dengan file backup [sumber].
/// Panggil hanya setelah database ditutup (lihat Pengaturan).
/// Fungsi murni (bisa diuji di VM).
Future<File> salinRestore(File sumber, File tujuan) async {
  if (!await sumber.exists()) {
    throw StateError('File backup tidak ditemukan: ${sumber.path}.');
  }
  return sumber.copy(tujuan.path);
}
