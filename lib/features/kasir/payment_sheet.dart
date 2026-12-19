import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/uang_input.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import 'cart.dart';
import 'kasir_provider.dart';
import 'payment_config.dart';
import 'receipt.dart';

/// Lembar pembayaran Kasir: pelanggan opsional (nama, no telp,
/// alamat), diskon, metode bayar, total, uang diterima + kembalian
/// otomatis (tunai), lalu simpan transaksi.
///
/// Urutan field: nama pelanggan → no telp → alamat → metode
/// pembayaran → total pembayaran → uang diterima → kembalian.
/// Total pembayaran tampil jelas sebelum kolom uang diterima.
/// Bila nama pelanggan yang diketik cocok dengan pelanggan yang
/// punya piutang (sisa > 0), jumlah piutangnya tampil di bawah
/// field nama.
///
/// Fitur pembayaran v1:
/// - Hanya metode yang diaktifkan di Pengaturan yang tampil
///   (Tunai selalu tersedia).
/// - Transfer/QRIS: tampilkan rekening / gambar QRIS + total, lalu
///   kasir menekan "Sudah Dibayar" setelah mengecek mutasi, baru
///   isi nominal dan Simpan. Gambar QRIS dan rekening bersifat
///   opsional — bila belum diatur, yang tampil hanya total bayar.
/// - Nominal diterima wajib untuk Tunai, Transfer, dan QRIS
///   (terisi otomatis sebesar total, bisa diubah); untuk Kredit
///   nominal berarti uang muka (boleh 0).
/// - Semua kolom Rupiah tampil dengan pemisah ribuan (100.000).
Future<void> showPaymentSheet(BuildContext context) async {
  final saleId = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const PaymentSheet(),
  );
  if (saleId == null || !context.mounted) return;
  final container = ProviderScope.containerOf(context);
  final db = container.read(databaseProvider);
  final detail = await db.getSaleWithItems(saleId);
  final tokoNama = await db.getSetting('toko_nama') ?? 'POS KASIR';
  final tokoAlamat = await db.getSetting('toko_alamat');
  final tokoTelepon = await db.getSetting('toko_telepon');
  final kertas = await db.getSetting('printer_kertas') ?? '80mm';
  final printer = await db.getSetting('printer_nama') ?? 'Belum diatur';
  final tampilkanHeader =
      (await db.getSetting('struk_tampilkan_header') ?? 'true') != 'false';
  String? pelangganNama;
  if (detail.sale.pelangganId != null) {
    final pelanggan = await (db.select(db.customers)
          ..where((c) => c.id.equals(detail.sale.pelangganId!)))
        .getSingleOrNull();
    pelangganNama = pelanggan?.nama;
  }
  if (context.mounted) {
    await showReceiptDialog(
      context,
      tokoNama: tokoNama,
      sale: detail.sale,
      items: detail.items,
      pelangganNama: pelangganNama,
      ukuranKertas: kertas,
      namaPrinter: printer,
      tokoAlamat: tampilkanHeader ? tokoAlamat : null,
      tokoTelepon: tampilkanHeader ? tokoTelepon : null,
    );
  }
}

class PaymentSheet extends ConsumerStatefulWidget {
  const PaymentSheet({super.key});

  @override
  ConsumerState<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<PaymentSheet> {
  String _metode = 'tunai';
  final _diskonController = TextEditingController(text: '0');
  final _uangController = TextEditingController();
  final _pelangganController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();
  int? _rekeningId;
  bool _sudahDibayar = false;
  bool _uangOtomatis = true;
  String? _error;
  bool _menyimpan = false;

  @override
  void dispose() {
    _diskonController.dispose();
    _uangController.dispose();
    _pelangganController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  int _parseAngka(String teks) => parseRupiahInput(teks);

  /// Nominal otomatis: total untuk tunai/transfer/qris, 0 untuk kredit
  /// (uang muka boleh 0).
  int _uangDefault(int total, String metode) =>
      metode == 'kredit' ? 0 : total;

  /// Sinkronkan isi kolom nominal dengan nilai otomatis, bila pengguna
  /// belum mengubahnya sendiri. Dipanggil sekali per frame lewat
  /// post-frame callback supaya tidak memicu setState di dalam build.
  void _sinkronUangOtomatis(int total, String metode) {
    if (!_uangOtomatis) return;
    final target = _uangDefault(total, metode);
    if (_parseAngka(_uangController.text) != target) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _uangController.text = formatRupiahPlain(target);
      });
    }
  }

  void _gantiMetode(String metode) {
    setState(() {
      _metode = metode;
      _sudahDibayar = false;
      _rekeningId = null;
      _uangOtomatis = true;
      _error = null;
    });
  }

  /// Total sisa piutang pelanggan yang namanya cocok dengan [nama]
  /// (cocok tanpa membedakan huruf besar/kecil). Piutang dicatat
  /// sebagai Debt tipe 'piutang' dengan kontakId = id pelanggan
  /// (dibuat createSale saat penjualan kredit). 0 bila nama kosong,
  /// pelanggan tidak ditemukan, atau tidak punya piutang bersisa.
  int _sisaPiutangPelanggan(
    String nama,
    List<Customer> customers,
    List<Debt> debts,
  ) {
    final namaCari = nama.trim().toLowerCase();
    if (namaCari.isEmpty) return 0;
    final pelanggan = customers
        .where((c) => c.nama.trim().toLowerCase() == namaCari)
        .firstOrNull;
    if (pelanggan == null) return 0;
    return debts
        .where(
          (d) =>
              d.tipe == 'piutang' &&
              d.kontakId == pelanggan.id &&
              d.sisa > 0,
        )
        .fold(0, (total, d) => total + d.sisa);
  }

  @override
  Widget build(BuildContext context) {
    final configAsync = ref.watch(paymentConfigProvider);
    return configAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => _isiLembar(
        const PaymentConfig(
          metodeAktif: {'tunai', 'transfer', 'qris', 'kredit'},
          qrisImagePath: null,
          rekeningAktif: [],
        ),
      ),
      data: (config) => _isiLembar(config),
    );
  }

  Widget _isiLembar(PaymentConfig config) {
    final cart = ref.watch(cartProvider);
    final customers = ref.watch(customersProvider).valueOrNull ?? const <Customer>[];
    final debts = ref.watch(debtsProvider).valueOrNull ?? const <Debt>[];
    final sisaPiutang = _sisaPiutangPelanggan(
      _pelangganController.text,
      customers,
      debts,
    );
    final subtotal = cart.subtotal;
    final diskon = _parseAngka(_diskonController.text);
    final total = hitungTotal(subtotal: subtotal, diskon: diskon);
    final uangDiterima = _parseAngka(_uangController.text);
    // Bila metode yang dipilih ternyata dimatikan di Pengaturan,
    // pakai tunai untuk tampilan dan penyimpanan lembar ini.
    final metodeTampil = semuaMetodeBayar
        .where((m) => config.metodeAktif.contains(m))
        .toList();
    final metode =
        metodeTampil.contains(_metode) ? _metode : 'tunai';
    final kembalian = metode == 'tunai'
        ? hitungKembalian(total: total, uangDiterima: uangDiterima)
        : 0;
    _sinkronUangOtomatis(total, metode);

    final perluKonfirmasi =
        (metode == 'transfer' || metode == 'qris') && !_sudahDibayar;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Pembayaran',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _BarisRingkasan(label: 'Subtotal', nilai: formatRupiah(subtotal)),
            const SizedBox(height: 12),
            TextField(
              controller: _diskonController,
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Diskon (Rp, opsional)',
                prefixIcon: Icon(Icons.percent_outlined),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pelangganController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Pelanggan (opsional)',
                hintText: 'Nama pelanggan',
                prefixIcon: Icon(Icons.person_outline),
              ),
              // Perbarui tampilan piutang di bawah field saat nama diketik.
              onChanged: (_) => setState(() {}),
            ),
            if (sisaPiutang > 0) ...[
              const SizedBox(height: 4),
              Text(
                'Piutang pelanggan ini: ${formatRupiah(sisaPiutang)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _teleponController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'No. Telp (opsional)',
                hintText: 'Nomor telepon pelanggan',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _alamatController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Alamat (opsional)',
                hintText: 'Alamat pelanggan',
                prefixIcon: Icon(Icons.home_outlined),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            RadioGroup<String>(
              groupValue: metode,
              onChanged: (value) {
                if (value != null) _gantiMetode(value);
              },
              child: Column(
                children: [
                  for (final metode in metodeTampil)
                    RadioListTile<String>(
                      title: Text(labelMetode(metode)),
                      value: metode,
                      contentPadding: EdgeInsets.zero,
                    ),
                ],
              ),
            ),
            if (metode == 'qris' && !_sudahDibayar)
              _KartuQris(config: config, total: total),
            if (metode == 'transfer' && !_sudahDibayar)
              _KartuTransfer(
                config: config,
                total: total,
                rekeningId: _rekeningId,
                onPilihRekening: (id) => setState(() => _rekeningId = id),
              ),
            if (metode == 'kredit')
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Penjualan kredit dicatat sebagai piutang pelanggan. '
                    'Isi nama pelanggan di atas. Nominal di bawah berarti '
                    'uang muka (boleh 0).',
                  ),
                ),
              ),
            if (perluKonfirmasi) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => setState(() => _sudahDibayar = true),
                child: const Text('Sudah Dibayar'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tekan "Sudah Dibayar" hanya setelah pembayaran terlihat '
                'di mutasi / aplikasi bank. Aplikasi tidak memverifikasi '
                'pembayaran otomatis.',
                style: TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
            if (!perluKonfirmasi) ...[
              const SizedBox(height: 12),
              // Total pembayaran tampil jelas sebelum kolom uang diterima.
              _BarisRingkasan(
                label: 'Total Bayar',
                nilai: formatRupiah(total),
                sorot: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _uangController,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                decoration: InputDecoration(
                  labelText: metode == 'kredit'
                      ? 'Uang Muka (Rp, boleh 0)'
                      : 'Uang Diterima (Rp) *',
                  prefixIcon: const Icon(Icons.payments_outlined),
                ),
                onChanged: (_) {
                  setState(() => _uangOtomatis = false);
                },
              ),
              if (metode == 'tunai') ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final nominal in {
                      total,
                      10000,
                      20000,
                      50000,
                      100000,
                    })
                      if (nominal > 0)
                        ActionChip(
                          label: Text(
                            nominal == total
                                ? 'Uang Pas'
                                : formatRupiah(nominal),
                          ),
                          onPressed: () {
                            _uangController.text =
                                formatRupiahPlain(nominal);
                            setState(() => _uangOtomatis = false);
                          },
                        ),
                  ],
                ),
                const SizedBox(height: 12),
                _BarisRingkasan(
                  label: 'Kembalian',
                  nilai: formatRupiah(kembalian < 0 ? 0 : kembalian),
                  sorot: true,
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _menyimpan ? null : () => _simpan(total: total, metode: metode),
                child: _menyimpan
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Simpan • ${formatRupiah(total)}'),
              ),
            ],
            const SizedBox(height: 12),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _simpan({required int total, required String metode}) async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) {
      setState(() => _error = 'Keranjang kosong.');
      return;
    }
    final diskon = _parseAngka(_diskonController.text);
    if (diskon > cart.subtotal) {
      setState(() => _error = 'Diskon tidak boleh lebih dari subtotal.');
      return;
    }
    final pelangganNama = _pelangganController.text.trim();
    final pelangganTelepon = _teleponController.text.trim();
    final pelangganAlamat = _alamatController.text.trim();
    if (metode == 'kredit' && pelangganNama.isEmpty) {
      setState(() => _error = 'Penjualan kredit wajib diisi nama pelanggan.');
      return;
    }
    if ((metode == 'transfer' || metode == 'qris') && !_sudahDibayar) {
      setState(
        () => _error =
            'Tekan "Sudah Dibayar" dulu setelah pembayaran diterima.',
      );
      return;
    }
    final uangDiterima = _parseAngka(_uangController.text);
    if (metode == 'tunai' ||
        metode == 'transfer' ||
        metode == 'qris') {
      if (uangDiterima < total) {
        setState(() => _error = 'Uang diterima kurang dari total bayar.');
        return;
      }
    } else if (metode == 'kredit') {
      if (uangDiterima > total) {
        setState(
          () => _error = 'Uang muka tidak boleh lebih dari total bayar.',
        );
        return;
      }
    }

    setState(() {
      _menyimpan = true;
      _error = null;
    });
    try {
      final db = ref.read(databaseProvider);
      final saleId = await db.createSale(
        items: cart.items
            .map(
              (item) => SaleItemInput(
                productId: item.product.id,
                nama: item.product.nama,
                harga: item.product.hargaJual,
                jumlah: item.jumlah,
              ),
            )
            .toList(),
        diskon: diskon,
        metode: metode,
        uangDiterima: metode == 'kredit'
            ? (uangDiterima > 0 ? uangDiterima : null)
            : uangDiterima,
        pelangganNama: pelangganNama.isEmpty ? null : pelangganNama,
        pelangganTelepon:
            pelangganTelepon.isEmpty ? null : pelangganTelepon,
        pelangganAlamat: pelangganAlamat.isEmpty ? null : pelangganAlamat,
      );
      ref.read(cartProvider.notifier).clear();
      if (mounted) Navigator.of(context).pop<int>(saleId);
    } catch (e) {
      if (mounted) {
        setState(() {
          _menyimpan = false;
          _error = 'Gagal menyimpan: $e';
        });
      }
    }
  }
}

/// Kartu tampilan QRIS sebelum konfirmasi: gambar QRIS toko (bila
/// sudah diatur) + total bayar. Bila gambar belum diatur, tampil
/// total saja + arahan scan QRIS yang ditempel di kasir.
class _KartuQris extends StatelessWidget {
  const _KartuQris({required this.config, required this.total});

  final PaymentConfig config;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pathMentah = config.qrisImagePath;
    final path = (pathMentah != null &&
            pathMentah.isNotEmpty &&
            File(pathMentah).existsSync())
        ? pathMentah
        : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (path != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(path),
                  height: 220,
                  fit: BoxFit.contain,
                ),
              )
            else
              const Text(
                'Minta pelanggan scan QRIS yang ditempel di kasir. '
                'Gambar QRIS bisa diatur di Pengaturan → Metode '
                'Pembayaran.',
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 8),
            _BarisRingkasan(
              label: 'Total Bayar',
              nilai: formatRupiah(total),
              sorot: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu tampilan Transfer sebelum konfirmasi: pilih rekening, lalu
/// nomor + nama pemilik + total tampil. Bila belum ada rekening,
/// tampil total saja + arahan.
class _KartuTransfer extends StatelessWidget {
  const _KartuTransfer({
    required this.config,
    required this.total,
    required this.rekeningId,
    required this.onPilihRekening,
  });

  final PaymentConfig config;
  final int total;
  final int? rekeningId;
  final ValueChanged<int?> onPilihRekening;

  @override
  Widget build(BuildContext context) {
    final rekeningList = config.rekeningAktif;
    final dipilih = rekeningList
        .where((r) => r.id == rekeningId)
        .firstOrNull;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (rekeningList.isEmpty)
              const Text(
                'Belum ada rekening yang diatur. Minta pelanggan '
                'transfer ke rekening toko. Rekening bisa diatur di '
                'Pengaturan → Metode Pembayaran.',
                textAlign: TextAlign.center,
              )
            else ...[
              DropdownButtonFormField<int>(
                initialValue: rekeningId,
                decoration: const InputDecoration(
                  labelText: 'Transfer ke rekening',
                ),
                items: [
                  for (final r in rekeningList)
                    DropdownMenuItem(
                      value: r.id,
                      child: Text('${r.bank} — ${r.nomor}'),
                    ),
                ],
                onChanged: onPilihRekening,
              ),
              if (dipilih != null) ...[
                const SizedBox(height: 8),
                Text('${dipilih.bank} — ${dipilih.nomor}'),
                if (dipilih.atasNama != null)
                  Text('Nama: ${dipilih.atasNama}'),
              ],
            ],
            const SizedBox(height: 8),
            _BarisRingkasan(
              label: 'Total Bayar',
              nilai: formatRupiah(total),
              sorot: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _BarisRingkasan extends StatelessWidget {
  const _BarisRingkasan({
    required this.label,
    required this.nilai,
    this.sorot = false,
  });

  final String label;
  final String nilai;
  final bool sorot;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          nilai,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: sorot ? 18 : 14,
          ),
        ),
      ],
    );
  }
}
