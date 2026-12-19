import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';

/// Kunci pengaturan di tabel `settings` untuk fitur pembayaran v1:
/// - `bayar_transfer`, `bayar_qris`, `bayar_kredit`: `true`/`false`,
///   metode aktif di Kasir. Tunai selalu tersedia (tidak ada toggle).
/// - `qris_gambar`: path file gambar QRIS toko di penyimpanan
///   aplikasi (kosong = belum diatur).
const kunciBayarTransfer = 'bayar_transfer';
const kunciBayarQris = 'bayar_qris';
const kunciBayarKredit = 'bayar_kredit';
const kunciQrisGambar = 'qris_gambar';

/// Semua kode metode pembayaran yang dikenal aplikasi.
const semuaMetodeBayar = ['tunai', 'transfer', 'qris', 'kredit'];

/// Apakah sebuah metode aktif di Kasir. Tunai selalu aktif.
bool isMetodeAktif(String metode, Map<String, String> pengaturan) {
  if (metode == 'tunai') return true;
  final kunci = switch (metode) {
    'transfer' => kunciBayarTransfer,
    'qris' => kunciBayarQris,
    'kredit' => kunciBayarKredit,
    _ => null,
  };
  if (kunci == null) return false;
  return (pengaturan[kunci] ?? 'true') != 'false';
}

/// Konfigurasi pembayaran yang dipakai lembar pembayaran Kasir.
class PaymentConfig {
  const PaymentConfig({
    required this.metodeAktif,
    required this.qrisImagePath,
    required this.rekeningAktif,
  });

  /// Kode metode yang tampil di Kasir (selalu berisi `tunai`).
  final Set<String> metodeAktif;

  /// Path file gambar QRIS toko, null bila belum diatur.
  final String? qrisImagePath;

  /// Rekening aktif untuk pilihan Transfer.
  final List<RekeningData> rekeningAktif;
}

/// Memuat konfigurasi pembayaran dari database.
final paymentConfigProvider = FutureProvider<PaymentConfig>((ref) async {
  final db = ref.watch(databaseProvider);
  final pengaturan = <String, String>{};
  for (final k in [
    kunciBayarTransfer,
    kunciBayarQris,
    kunciBayarKredit,
    kunciQrisGambar,
  ]) {
    pengaturan[k] = await db.getSetting(k) ?? '';
  }
  final qrisPath = pengaturan[kunciQrisGambar];
  return PaymentConfig(
    metodeAktif: {
      for (final m in semuaMetodeBayar)
        if (isMetodeAktif(m, pengaturan)) m,
    },
    qrisImagePath: (qrisPath == null || qrisPath.isEmpty) ? null : qrisPath,
    rekeningAktif: await db.getRekeningAktif(),
  );
});
