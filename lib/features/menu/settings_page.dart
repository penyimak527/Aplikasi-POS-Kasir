import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/theme_provider.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../kasir/receipt.dart';
import 'backup_service.dart';
import 'payment_settings_page.dart';

/// Pengaturan (Tahap 6): profil toko, tema, struk & printer,
/// dan backup & restore.
///
/// Kunci pengaturan di tabel `settings`:
/// - `toko_nama`, `toko_alamat`, `toko_telepon`: profil toko,
///   tampil di header struk.
/// - `printer_nama`: nama printer (bebas diisi pengguna).
/// - `printer_kertas`: `58mm` atau `80mm`.
/// - `struk_tampilkan_header`: `true`/`false`, tampilkan nama +
///   alamat + telepon toko di struk.
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  int _refreshKey = 0;

  void _muatUlang() => setState(() => _refreshKey++);

  Future<Map<String, String>> _muatPengaturan() async {
    final db = ref.read(databaseProvider);
    final kunci = [
      'toko_nama',
      'toko_alamat',
      'toko_telepon',
      'printer_nama',
      'printer_kertas',
      'struk_tampilkan_header',
    ];
    final hasil = <String, String>{};
    for (final k in kunci) {
      hasil[k] = await db.getSetting(k) ?? '';
    }
    return hasil;
  }

  Future<void> _simpan(String kunci, String nilai) async {
    final db = ref.read(databaseProvider);
    await db.upsertSetting(kunci, nilai);
    _muatUlang();
  }

  Future<void> _editTeks({
    required String judul,
    required String kunci,
    required String nilaiAwal,
    String? hint,
  }) async {
    final controller = TextEditingController(text: nilaiAwal);
    final hasil = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(judul),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: hint),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (hasil != null) {
      await _simpan(kunci, hasil);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Pengaturan disimpan.')));
      }
    }
  }

  Future<void> _editProfilToko(Map<String, String> pengaturan) async {
    final nama = TextEditingController(text: pengaturan['toko_nama']);
    final alamat = TextEditingController(text: pengaturan['toko_alamat']);
    final telepon = TextEditingController(text: pengaturan['toko_telepon']);
    final simpan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profil Toko'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nama,
                decoration: const InputDecoration(labelText: 'Nama toko *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: alamat,
                decoration: const InputDecoration(labelText: 'Alamat'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: telepon,
                decoration: const InputDecoration(labelText: 'Telepon'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              const Text(
                'Nama, alamat, dan telepon toko tampil di header struk.',
                style: TextStyle(fontSize: 12),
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
    if (simpan == true) {
      final db = ref.read(databaseProvider);
      await db.upsertSetting('toko_nama', nama.text.trim());
      await db.upsertSetting('toko_alamat', alamat.text.trim());
      await db.upsertSetting('toko_telepon', telepon.text.trim());
      _muatUlang();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profil toko disimpan.')));
      }
    }
  }

  Future<void> _pratinjauStruk(Map<String, String> pengaturan) async {
    final tampilkanHeader =
        (pengaturan['struk_tampilkan_header'] ?? 'true') != 'false';
    final nama = tampilkanHeader
        ? (pengaturan['toko_nama']!.isEmpty
              ? 'POS KASIR'
              : pengaturan['toko_nama']!)
        : 'POS KASIR';
    final contohSale = Sale(
      id: 0,
      nomor: 'TRX-CONTOH-0001',
      tanggal: DateTime.now(),
      subtotal: 20000,
      diskon: 0,
      total: 20000,
      metode: 'tunai',
      uangDiterima: 20000,
      kembalian: 0,
      status: 'selesai',
    );
    final contohItems = [
      SaleItem(
        id: 0,
        saleId: 0,
        namaSnapshot: 'Contoh Produk',
        hargaSnapshot: 10000,
        hargaModal: 0,
        jumlah: 2,
        subtotal: 20000,
      ),
    ];
    final teks = buildReceiptText(
      tokoNama: nama,
      sale: contohSale,
      items: contohItems,
      tokoAlamat: tampilkanHeader ? pengaturan['toko_alamat'] : null,
      tokoTelepon: tampilkanHeader ? pengaturan['toko_telepon'] : null,
    );
    await showPrintPreviewDialog(
      context,
      teksStruk: teks,
      ukuranKertas: pengaturan['printer_kertas']!.isEmpty
          ? '80mm'
          : pengaturan['printer_kertas']!,
      namaPrinter: pengaturan['printer_nama']!.isEmpty
          ? 'Belum diatur'
          : pengaturan['printer_nama']!,
    );
  }

  Future<void> _backup() async {
    try {
      final file = await buatBackup();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Backup database POS KASIR',
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup tersimpan: ${file.path.split('/').last}'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup gagal: $e')),
        );
      }
    }
  }

  Future<void> _restore() async {
    final hasil = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['db', 'sqlite'],
    );
    final path = hasil.singleOrNull?.path;
    if (path == null) return;
    if (!mounted) return;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pulihkan Database?'),
        content: const Text(
          'Data saat ini akan diganti dengan isi file backup. '
          'Setelah pulih, tutup dan buka lagi aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      final db = ref.read(databaseProvider);
      final tujuan = await cariFileDatabase();
      if (tujuan == null) {
        throw StateError('File database aplikasi tidak ditemukan.');
      }
      await db.close();
      await salinRestore(File(path), tujuan);
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Database Dipulihkan'),
            content: const Text(
              'File backup sudah disalin. Tutup dan buka lagi aplikasi '
              'untuk memakai data yang dipulihkan.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Mengerti'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore gagal: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeAsync = ref.watch(themeModeProvider);
    final themeMode = themeAsync.valueOrNull ?? ThemeMode.system;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: FutureBuilder<Map<String, String>>(
        key: ValueKey(_refreshKey),
        future: _muatPengaturan(),
        builder: (context, snapshot) {
          final pengaturan = snapshot.data ?? const <String, String>{};
          final tokoNama = pengaturan['toko_nama'] ?? '';
          final tokoAlamat = pengaturan['toko_alamat'] ?? '';
          final tokoTelepon = pengaturan['toko_telepon'] ?? '';
          final printerNama = pengaturan['printer_nama'] ?? '';
          final printerKertas = pengaturan['printer_kertas'] ?? '80mm';
          final tampilkanHeader =
              (pengaturan['struk_tampilkan_header'] ?? 'true') != 'false';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Profil Toko',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.store_outlined),
                  title: Text(
                    tokoNama.isEmpty ? 'Nama toko belum diisi' : tokoNama,
                  ),
                  subtitle: Text(
                    [
                      if (tokoAlamat.isNotEmpty) tokoAlamat,
                      if (tokoTelepon.isNotEmpty) 'Telp: $tokoTelepon',
                    ].join('\n').isEmpty
                        ? 'Ketuk untuk mengisi nama, alamat, dan telepon toko'
                        : [
                            if (tokoAlamat.isNotEmpty) tokoAlamat,
                            if (tokoTelepon.isNotEmpty) 'Telp: $tokoTelepon',
                          ].join('\n'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editProfilToko(pengaturan),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tema',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: RadioGroup<ThemeMode>(
                  groupValue: themeMode,
                  onChanged: (mode) {
                    if (mode != null) {
                      ref.read(themeModeProvider.notifier).setTheme(mode);
                    }
                  },
                  child: Column(
                    children: [
                      for (final entry in [
                        (ThemeMode.light, 'Terang', Icons.light_mode_outlined),
                        (ThemeMode.dark, 'Gelap', Icons.dark_mode_outlined),
                        (
                          ThemeMode.system,
                          'System',
                          Icons.settings_system_daydream_outlined
                        ),
                      ])
                        RadioListTile<ThemeMode>(
                          title: Text(entry.$2),
                          secondary: Icon(entry.$3),
                          value: entry.$1,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Struk & Printer',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.print_outlined),
                      title: const Text('Nama Printer'),
                      subtitle: Text(
                        printerNama.isEmpty ? 'Belum diatur' : printerNama,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _editTeks(
                        judul: 'Nama Printer',
                        kunci: 'printer_nama',
                        nilaiAwal: printerNama,
                        hint: 'Contoh: Printer Kasir',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.receipt_outlined),
                      title: const Text('Ukuran Kertas'),
                      subtitle: Text(printerKertas.isEmpty ? '80mm' : printerKertas),
                      trailing: DropdownButton<String>(
                        value: printerKertas.isEmpty ? '80mm' : printerKertas,
                        items: const [
                          DropdownMenuItem(value: '58mm', child: Text('58mm')),
                          DropdownMenuItem(value: '80mm', child: Text('80mm')),
                        ],
                        onChanged: (nilai) {
                          if (nilai != null) {
                            _simpan('printer_kertas', nilai);
                          }
                        },
                      ),
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.storefront_outlined),
                      title: const Text('Tampilkan Header Toko di Struk'),
                      subtitle: const Text(
                        'Nama, alamat, dan telepon toko di bagian atas struk',
                      ),
                      value: tampilkanHeader,
                      onChanged: (nilai) =>
                          _simpan('struk_tampilkan_header', nilai.toString()),
                    ),
                    ListTile(
                      leading: const Icon(Icons.preview_outlined),
                      title: const Text('Pratinjau & Cetak Struk'),
                      subtitle: const Text(
                        'Lihat contoh struk sesuai pengaturan printer',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pratinjauStruk(pengaturan),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Text(
                        'Pencetakan Bluetooth/thermal belum tersedia di '
                        'perangkat ini; tombol Cetak menampilkan pratinjau '
                        'dan pesan tersebut.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Backup & Restore',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.backup_outlined),
                      title: const Text('Backup Database'),
                      subtitle: const Text(
                        'Salin file database ke Unduhan dan bagikan',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _backup,
                    ),
                    ListTile(
                      leading: const Icon(Icons.restore_outlined),
                      title: const Text('Restore Database'),
                      subtitle: const Text(
                        'Pilih file backup (.db) untuk mengganti data',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _restore,
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Text(
                        'Setelah restore, tutup dan buka lagi aplikasi '
                        'untuk memakai data yang dipulihkan.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _SettingRow(
                icon: Icons.people_outlined,
                title: 'Pengguna & Hak Akses',
                subtitle: 'Pemilik, Kasir',
              ),
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: const Text('Metode Pembayaran'),
                  subtitle: const Text(
                    'Aktifkan metode, gambar QRIS, rekening Transfer',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const PaymentSettingsPage(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'POS KASIR versi 0.6.0 (Tahap 6)',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title hadir di tahap berikutnya.')),
          );
        },
      ),
    );
  }
}
