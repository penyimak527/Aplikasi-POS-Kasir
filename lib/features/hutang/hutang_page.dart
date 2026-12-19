import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/uang_input.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pagination_controls.dart';
import '../kasir/receipt.dart';
import '../keuangan/kas_labels.dart';

/// Format tanggal saja (tanpa jam), contoh: 20/11/2026.
String _formatTanggal(DateTime tanggal) {
  final hari = tanggal.day.toString().padLeft(2, '0');
  final bulan = tanggal.month.toString().padLeft(2, '0');
  return '$hari/$bulan/${tanggal.year}';
}

/// Hutang & Piutang: satu halaman dua tab dari tabel `debts` +
/// `debt_payments`. Tiap kartu: nama supplier/pelanggan, total,
/// sudah dibayar, sisa, jatuh tempo, dan status Lunas/Belum Lunas.
/// Aksi: bayar sebagian, lunasi, riwayat pembayaran.
/// Pembayaran lama tidak bisa diubah atau dihapus; koreksi hanya
/// lewat pencatatan pembayaran baru dengan catatan yang jelas.
class HutangPage extends ConsumerWidget {
  const HutangPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Hutang & Piutang'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Hutang Pembelian'),
              Tab(text: 'Piutang Pelanggan'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _DaftarHutang(tipe: 'hutang'),
            _DaftarHutang(tipe: 'piutang'),
          ],
        ),
      ),
    );
  }
}

class _DaftarHutang extends ConsumerStatefulWidget {
  const _DaftarHutang({required this.tipe});

  final String tipe;

  @override
  ConsumerState<_DaftarHutang> createState() => _DaftarHutangState();
}

class _DaftarHutangState extends ConsumerState<_DaftarHutang> {
  int _halaman = 1;
  int _perHalaman = 10;

  bool get _isHutang => widget.tipe == 'hutang';

  @override
  Widget build(BuildContext context) {
    final debtsAsync = ref.watch(debtsProvider);
    final customersAsync = ref.watch(customersProvider);
    final suppliersAsync = ref.watch(suppliersProvider);
    return debtsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text('Gagal memuat data: $error')),
      data: (debts) {
        final daftar = debts.where((d) => d.tipe == widget.tipe).toList();
        final customers = customersAsync.valueOrNull;
        final suppliers = suppliersAsync.valueOrNull;
        final namaKontak = <int, String>{
          for (final c in customers ?? []) c.id: c.nama,
          for (final s in suppliers ?? []) s.id: s.nama,
        };
        // Nama pelanggan dan supplier bisa sama id-nya (tabel berbeda);
        // hutang memakai suppliers, piutang memakai customers.
        String namaUntuk(Debt debt) {
          if (debt.kontakId == null) return 'Tanpa nama';
          if (_isHutang) {
            final supplier = (suppliers ?? [])
                .where((s) => s.id == debt.kontakId)
                .firstOrNull;
            if (supplier != null) return supplier.nama;
          } else {
            final customer = (customers ?? [])
                .where((c) => c.id == debt.kontakId)
                .firstOrNull;
            if (customer != null) return customer.nama;
          }
          return namaKontak[debt.kontakId!] ?? 'Kontak #${debt.kontakId}';
        }

        if (daftar.isEmpty) {
          return EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: _isHutang
                ? 'Belum ada hutang'
                : 'Belum ada piutang',
            message: _isHutang
                ? 'Pembelian kredit dari supplier akan tercatat '
                      'di sini sebagai hutang.'
                : 'Penjualan kredit ke pelanggan akan tercatat '
                      'di sini sebagai piutang.',
          );
        }

        final totalSisa = daftar
            .where((d) => d.status == 'belum_lunas')
            .fold<int>(0, (sum, d) => sum + d.sisa);
        final jumlahBelumLunas = daftar
            .where((d) => d.status == 'belum_lunas')
            .length;

        // Paginasi: hanya sebagian daftar yang tampil per halaman.
        final totalHalaman = hitungTotalHalaman(daftar.length, _perHalaman);
        final halamanAktif = _halaman.clamp(1, totalHalaman);
        final mulai = (halamanAktif - 1) * _perHalaman;
        final tampil = daftar.skip(mulai).take(_perHalaman).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Card(
                color: Theme.of(
                  context,
                ).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Sisa ${_isHutang ? 'Hutang' : 'Piutang'}',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium,
                            ),
                            Text(
                              formatRupiah(totalSisa),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '$jumlahBelumLunas belum lunas',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: tampil.length,
                itemBuilder: (context, index) {
                  final debt = tampil[index];
                  final lunas = debt.status == 'lunas';
                  final batal = debt.status == 'batal';
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  namaUntuk(debt),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(labelStatusHutang(debt.status)),
                                backgroundColor: warnaStatusHutang(
                                  debt.status,
                                  Theme.of(context).colorScheme,
                                ).withValues(alpha: 0.15),
                                labelStyle: TextStyle(
                                  color: warnaStatusHutang(
                                    debt.status,
                                    Theme.of(context).colorScheme,
                                  ),
                                  fontWeight: FontWeight.bold,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Total: ${formatRupiah(debt.total)} • '
                            'Sudah dibayar: ${formatRupiah(debt.sudahDibayar)}',
                          ),
                          Text(
                            'Sisa: ${formatRupiah(debt.sisa)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            debt.jatuhTempo == null
                                ? 'Jatuh tempo: tidak ada'
                                : 'Jatuh tempo: ${_formatTanggal(debt.jatuhTempo!)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: batal || lunas
                                      ? null
                                      : () => _bukaBayar(
                                            context,
                                            ref,
                                            debt,
                                            lunasi: false,
                                          ),
                                  icon: Icon(
                                    _isHutang
                                        ? Icons.payments_outlined
                                        : Icons.attach_money_outlined,
                                  ),
                                  label: Text(
                                    _isHutang
                                        ? 'Bayar Sebagian'
                                        : 'Terima Sebagian',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: batal || lunas
                                      ? null
                                      : () => _bukaBayar(
                                            context,
                                            ref,
                                            debt,
                                            lunasi: true,
                                          ),
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: const Text('Lunasi'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'Riwayat pembayaran',
                                onPressed: () => _bukaRiwayat(
                                  context,
                                  ref,
                                  debt,
                                  namaUntuk(debt),
                                ),
                                icon: const Icon(Icons.history_outlined),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (totalHalaman > 1)
              PaginationControls(
                currentPage: halamanAktif,
                totalPages: totalHalaman,
                onPageChanged: (halaman) =>
                    setState(() => _halaman = halaman),
                perPage: _perHalaman,
                onPerPageChanged: (perHalaman) => setState(() {
                  _perHalaman = perHalaman;
                  _halaman = 1;
                }),
              ),
          ],
        );
      },
    );
  }

  Future<void> _bukaBayar(
    BuildContext context,
    WidgetRef ref,
    Debt debt, {
    required bool lunasi,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) =>
          _DialogBayar(debt: debt, lunasi: lunasi),
    );
  }

  Future<void> _bukaRiwayat(
    BuildContext context,
    WidgetRef ref,
    Debt debt,
    String namaKontak,
  ) async {
    final db = ref.read(databaseProvider);
    final payments = await db.getDebtPayments(debt.id);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Riwayat — $namaKontak'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total: ${formatRupiah(debt.total)} • '
                'Sudah dibayar: ${formatRupiah(debt.sudahDibayar)} • '
                'Sisa: ${formatRupiah(debt.sisa)}',
              ),
              const SizedBox(height: 12),
              if (payments.isEmpty)
                const Text('Belum ada pembayaran.')
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final p = payments[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.receipt_outlined,
                        ),
                        title: Text(formatRupiah(p.jumlah)),
                        subtitle: Text(
                          '${_formatTanggal(p.tanggal)}'
                          '${p.metode != null ? ' • ${labelMetode(p.metode!)}' : ''}'
                          '${p.catatan != null ? '\n${p.catatan}' : ''}',
                        ),
                        isThreeLine: p.catatan != null,
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),
              const Text(
                'Pembayaran yang sudah tercatat tidak bisa diubah '
                'atau dihapus. Bila salah catat, catat pembayaran '
                'koreksi baru dengan catatan yang jelas.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

/// Dialog bayar hutang / terima piutang (sebagian atau lunasi).
/// Dibuat lebih lebar dari AlertDialog biasa (inset horizontal 16,
/// lebar maksimum 560) agar leluasa menginput, tetap aman di layar
/// kecil karena seluruh isi bisa di-scroll.
class _DialogBayar extends ConsumerStatefulWidget {
  const _DialogBayar({required this.debt, required this.lunasi});

  final Debt debt;
  final bool lunasi;

  @override
  ConsumerState<_DialogBayar> createState() => _DialogBayarState();
}

class _DialogBayarState extends ConsumerState<_DialogBayar> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _jumlahController;
  final _catatanController = TextEditingController();
  String _metode = 'tunai';
  int? _akunId;
  late DateTime _tanggal;
  bool _menyimpan = false;

  bool get _isHutang => widget.debt.tipe == 'hutang';

  @override
  void initState() {
    super.initState();
    _jumlahController = TextEditingController(
      text: widget.lunasi ? formatRupiahPlain(widget.debt.sisa) : '',
    );
    _tanggal = DateTime.now();
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  int _parseJumlah(String teks) {
    return int.tryParse(teks.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  Future<void> _pilihTanggal() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (dipilih != null) {
      setState(() => _tanggal = dipilih);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(cashAccountsProvider);
    final accounts = accountsAsync.valueOrNull ?? [];
    // Akun default: "Kas", atau akun pertama.
    final akunDefault = accounts
        .where((a) => a.nama == 'Kas')
        .firstOrNull ?? accounts.firstOrNull;
    _akunId ??= akunDefault?.id;
    final akunTerpilih = accounts
        .where((a) => a.id == _akunId)
        .firstOrNull;
    final jumlah = _parseJumlah(_jumlahController.text);
    final kembalian = jumlah - widget.debt.sisa;
    final saldoTidakCukup = _isHutang &&
        akunTerpilih != null &&
        jumlah > 0 &&
        jumlah > akunTerpilih.saldo;
    // Akun untuk banner peringatan (non-null bila saldo tidak cukup).
    final akunPeringatan = saldoTidakCukup ? akunTerpilih : null;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isHutang
                        ? (widget.lunasi ? 'Lunasi Hutang' : 'Bayar Hutang')
                        : (widget.lunasi
                              ? 'Lunasi Piutang'
                              : 'Terima Piutang'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sisa: ${formatRupiah(widget.debt.sisa)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _jumlahController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [RupiahInputFormatter()],
                        decoration: const InputDecoration(
                          labelText: 'Jumlah (Rp) *',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        validator: (value) {
                          final j = _parseJumlah(value ?? '');
                          if (j <= 0) return 'Jumlah harus lebih dari 0.';
                          // Nominal BOLEH lebih besar dari sisa: kelebihannya
                          // tampil sebagai kembalian dan payDebt meng-clamp
                          // yang dicatat sebesar sisa (hutang jadi lunas).
                          return null;
                        },
                        onChanged: (_) => setState(() {}),
                      ),
                      if (kembalian > 0) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Kembalian: ${formatRupiah(kembalian)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _metode,
                        decoration: const InputDecoration(
                          labelText: 'Metode *',
                          prefixIcon: Icon(Icons.credit_card_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'tunai',
                            child: Text('Tunai'),
                          ),
                          DropdownMenuItem(
                            value: 'transfer',
                            child: Text('Transfer'),
                          ),
                          DropdownMenuItem(
                            value: 'qris',
                            child: Text('QRIS'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _metode = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: _akunId,
                        decoration: const InputDecoration(
                          labelText: 'Akun Kas/Bank *',
                          prefixIcon: Icon(
                            Icons.account_balance_outlined,
                          ),
                        ),
                        items: [
                          for (final akun in accounts)
                            DropdownMenuItem<int>(
                              value: akun.id,
                              child: Text(
                                '${akun.nama} (${formatRupiah(akun.saldo)})',
                              ),
                            ),
                        ],
                        onChanged: (value) =>
                            setState(() => _akunId = value),
                        validator: (value) {
                          if (value == null) return 'Pilih akun dulu.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: _pilihTanggal,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Tanggal',
                            prefixIcon: Icon(
                              Icons.calendar_today_outlined,
                            ),
                          ),
                          child: Text(_formatTanggal(_tanggal)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _catatanController,
                        decoration: const InputDecoration(
                          labelText: 'Catatan',
                          hintText: 'Opsional',
                          prefixIcon: Icon(Icons.note_outlined),
                        ),
                      ),
                      if (akunPeringatan != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Peringatan: saldo ${akunPeringatan.nama} '
                            '(${formatRupiah(akunPeringatan.saldo)}) tidak '
                            'mencukupi pembayaran ini. Pembayaran tetap bisa '
                            'disimpan dan saldo boleh menjadi negatif.',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _menyimpan
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _menyimpan ? null : _simpan,
                      child: const Text('Simpan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      // Nominal dikirim apa adanya (boleh > sisa); payDebt meng-clamp
      // yang dicatat sebesar sisa dan melunasi hutang/piutang.
      await ref.read(databaseProvider).payDebt(
            debtId: widget.debt.id,
            jumlah: _parseJumlah(_jumlahController.text),
            metode: _metode,
            akunId: _akunId,
            tanggal: _tanggal,
            catatan: _catatanController.text.trim().isEmpty
                ? null
                : _catatanController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isHutang
                  ? 'Pembayaran hutang tersimpan.'
                  : 'Penerimaan piutang tersimpan.',
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    }
  }
}
