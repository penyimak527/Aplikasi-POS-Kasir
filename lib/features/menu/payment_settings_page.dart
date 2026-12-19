import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../kasir/payment_config.dart';

/// Pengaturan Metode Pembayaran (fitur pembayaran v1):
/// toggle tiap metode, gambar QRIS toko, dan daftar rekening Transfer.
///
/// - Tunai selalu tersedia (tidak bisa dimatikan).
/// - Gambar QRIS dan rekening bersifat opsional: bila belum diatur,
///   Kasir tetap bisa dipakai — yang tampil hanya total bayar.
/// - Gambar QRIS yang dipilih disalin ke penyimpanan aplikasi
///   (bukan sekadar path galeri) supaya tetap ada walau file asli
///   dihapus dari galeri.
class PaymentSettingsPage extends ConsumerStatefulWidget {
  const PaymentSettingsPage({super.key});

  @override
  ConsumerState<PaymentSettingsPage> createState() =>
      _PaymentSettingsPageState();
}

class _PaymentSettingsPageState extends ConsumerState<PaymentSettingsPage> {
  int _refreshKey = 0;

  void _muatUlang() {
    setState(() => _refreshKey++);
    ref.invalidate(paymentConfigProvider);
  }

  Future<Map<String, String>> _muatPengaturan() async {
    final db = ref.read(databaseProvider);
    final hasil = <String, String>{};
    for (final k in [
      kunciBayarTransfer,
      kunciBayarQris,
      kunciBayarKredit,
      kunciQrisGambar,
    ]) {
      hasil[k] = await db.getSetting(k) ?? '';
    }
    return hasil;
  }

  Future<void> _simpanMetode(String kunci, bool aktif) async {
    final db = ref.read(databaseProvider);
    await db.upsertSetting(kunci, aktif.toString());
    _muatUlang();
  }

  Future<void> _pilihGambarQris(String? pathLama) async {
    final hasil = await FilePicker.pickFiles(type: FileType.image);
    final path = hasil.singleOrNull?.path;
    if (path == null) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final sumber = File(path);
      final ekstensi = path.contains('.')
          ? path.substring(path.lastIndexOf('.'))
          : '.jpg';
      final tujuan = File('${dir.path}/qris_gambar$ekstensi');
      await sumber.copy(tujuan.path);
      // Hapus file gambar lama bila namanya berbeda.
      if (pathLama != null &&
          pathLama.isNotEmpty &&
          pathLama != tujuan.path) {
        try {
          await File(pathLama).delete();
        } catch (_) {
          // File lama sudah tidak ada — abaikan.
        }
      }
      final db = ref.read(databaseProvider);
      await db.upsertSetting(kunciQrisGambar, tujuan.path);
      _muatUlang();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gambar QRIS disimpan.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan gambar QRIS: $e')),
        );
      }
    }
  }

  Future<void> _hapusGambarQris(String? pathLama) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus gambar QRIS?'),
        content: const Text(
          'Di Kasir, pembayaran QRIS tetap bisa dipakai — yang tampil '
          'hanya total bayar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    if (pathLama != null && pathLama.isNotEmpty) {
      try {
        await File(pathLama).delete();
      } catch (_) {
        // File sudah tidak ada — abaikan.
      }
    }
    final db = ref.read(databaseProvider);
    await db.deleteSetting(kunciQrisGambar);
    _muatUlang();
  }

  Future<void> _editRekening({RekeningData? rekening}) async {
    final bank = TextEditingController(text: rekening?.bank ?? '');
    final nomor = TextEditingController(text: rekening?.nomor ?? '');
    final atasNama = TextEditingController(text: rekening?.atasNama ?? '');
    final simpan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          rekening == null ? 'Tambah Rekening' : 'Edit Rekening',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: bank,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Bank / e-wallet *',
                  hintText: 'Contoh: BCA, BRI, DANA',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nomor,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nomor rekening *',
                  hintText: 'Contoh: 1234567890',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: atasNama,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Atas nama',
                  hintText: 'Contoh: Toko Serba Ada',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (simpan != true) return;
    if (bank.text.trim().isEmpty || nomor.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bank dan nomor rekening wajib diisi.'),
          ),
        );
      }
      return;
    }
    final db = ref.read(databaseProvider);
    final atasNamaTeks = atasNama.text.trim();
    if (rekening == null) {
      await db.insertRekening(
        RekeningCompanion.insert(
          bank: bank.text.trim(),
          nomor: nomor.text.trim(),
          atasNama: Value(
            atasNamaTeks.isEmpty ? null : atasNamaTeks,
          ),
        ),
      );
    } else {
      await db.updateRekening(
        rekening.id,
        RekeningCompanion(
          bank: Value(bank.text.trim()),
          nomor: Value(nomor.text.trim()),
          atasNama: Value(
            atasNamaTeks.isEmpty ? null : atasNamaTeks,
          ),
        ),
      );
    }
    _muatUlang();
  }

  Future<void> _hapusRekening(RekeningData rekening) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus rekening?'),
        content: Text(
          '${rekening.bank} — ${rekening.nomor} akan dihapus dari '
          'daftar. Riwayat penjualan tidak berubah.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    final db = ref.read(databaseProvider);
    await db.deleteRekening(rekening.id);
    _muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    final rekeningAsync = ref.watch(rekeningProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Metode Pembayaran')),
      body: FutureBuilder<Map<String, String>>(
        key: ValueKey(_refreshKey),
        future: _muatPengaturan(),
        builder: (context, snapshot) {
          final pengaturan = snapshot.data ?? const <String, String>{};
          final qrisPathMentah = pengaturan[kunciQrisGambar];
          final qrisPath = (qrisPathMentah != null &&
                  qrisPathMentah.isNotEmpty &&
                  File(qrisPathMentah).existsSync())
              ? qrisPathMentah
              : null;
          final qrisAda = qrisPath != null;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Metode Pembayaran',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    const SwitchListTile(
                      secondary: Icon(Icons.payments_outlined),
                      title: Text('Tunai'),
                      subtitle: Text('Selalu tersedia di Kasir'),
                      value: true,
                      onChanged: null,
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.account_balance_outlined),
                      title: const Text('Transfer'),
                      subtitle: const Text('Tampilkan pilihan rekening di Kasir'),
                      value: isMetodeAktif('transfer', pengaturan),
                      onChanged: (nilai) =>
                          _simpanMetode(kunciBayarTransfer, nilai),
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.qr_code_outlined),
                      title: const Text('QRIS'),
                      subtitle: const Text('Tampilkan kode QR di Kasir'),
                      value: isMetodeAktif('qris', pengaturan),
                      onChanged: (nilai) =>
                          _simpanMetode(kunciBayarQris, nilai),
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.credit_card_outlined),
                      title: const Text('Kredit'),
                      subtitle: const Text('Dicatat sebagai piutang'),
                      value: isMetodeAktif('kredit', pengaturan),
                      onChanged: (nilai) =>
                          _simpanMetode(kunciBayarKredit, nilai),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Gambar QRIS',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (qrisPath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(qrisPath),
                            height: 220,
                            fit: BoxFit.contain,
                          ),
                        )
                      else
                        const Text(
                          'Belum ada gambar QRIS. QRIS tetap bisa dipakai '
                          'di Kasir — yang tampil hanya total bayar, '
                          'pelanggan scan QRIS yang ditempel di kasir.',
                          style: TextStyle(fontSize: 12),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _pilihGambarQris(qrisPath),
                              icon: const Icon(Icons.upload_outlined),
                              label: Text(
                                qrisAda ? 'Ganti Gambar' : 'Pilih Gambar QRIS',
                              ),
                            ),
                          ),
                          if (qrisAda) ...[
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => _hapusGambarQris(qrisPath),
                              child: const Text('Hapus'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Rekening Transfer',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              rekeningAsync.when(
                loading: () => const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (error, _) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Gagal memuat rekening: $error'),
                  ),
                ),
                data: (rekeningList) => Card(
                  child: Column(
                    children: [
                      if (rekeningList.isEmpty)
                        const ListTile(
                          title: Text('Belum ada rekening'),
                          subtitle: Text(
                            'Transfer tetap bisa dipakai di Kasir — yang '
                            'tampil hanya total bayar.',
                          ),
                        ),
                      for (final rekening in rekeningList)
                        ListTile(
                          leading: const Icon(
                            Icons.account_balance_outlined,
                          ),
                          title: Text(
                            '${rekening.bank} — ${rekening.nomor}',
                          ),
                          subtitle: Text(
                            rekening.atasNama ?? 'Tanpa nama pemilik',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: rekening.aktif,
                                onChanged: (nilai) async {
                                  final db = ref.read(databaseProvider);
                                  await db.updateRekening(
                                    rekening.id,
                                    RekeningCompanion(
                                      aktif: Value(nilai),
                                    ),
                                  );
                                  _muatUlang();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Hapus rekening',
                                onPressed: () => _hapusRekening(rekening),
                              ),
                            ],
                          ),
                          onTap: () => _editRekening(rekening: rekening),
                        ),
                      ListTile(
                        leading: const Icon(Icons.add),
                        title: const Text('Tambah Rekening'),
                        onTap: () => _editRekening(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
