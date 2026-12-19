import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/uang_input.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pagination_controls.dart';
import 'cash_movement_form_page.dart';
import 'kas_labels.dart';

/// Keuangan: 4 tab — Kas/Bank, Pemasukan, Pengeluaran, Riwayat Kas.
/// - Kas/Bank: daftar akun kas/bank + saldo, tambah akun baru.
/// - Pemasukan: form Pemasukan Lainnya + daftar uang masuk.
/// - Pengeluaran: form Pengeluaran + daftar uang keluar.
/// - Riwayat: seluruh pergerakan kas dari `cash_movements` lengkap
///   dengan saldo berjalan (total semua akun).
/// Penjualan tunai, bayar hutang, dan terima piutang SUDAH mencatat
/// kas di metodenya masing-masing — form di sini hanya untuk
/// pencatatan manual, supaya tidak ada pencatatan ganda.
/// Saldo kas BOLEH negatif: aplikasi menampilkan peringatan di UI,
/// tidak menolak transaksi.
class KeuanganPage extends ConsumerStatefulWidget {
  const KeuanganPage({super.key});

  @override
  ConsumerState<KeuanganPage> createState() => _KeuanganPageState();
}

class _KeuanganPageState extends ConsumerState<KeuanganPage> {
  int _halamanMasuk = 1;
  int _halamanKeluar = 1;
  int _halamanRiwayat = 1;
  int _perHalaman = 10;

  void _resetHalaman() {
    _halamanMasuk = 1;
    _halamanKeluar = 1;
    _halamanRiwayat = 1;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Keuangan'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Kas/Bank'),
              Tab(text: 'Pemasukan'),
              Tab(text: 'Pengeluaran'),
              Tab(text: 'Riwayat'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const _TabAkun(),
            _TabArus(
              tipe: 'masuk',
              currentPage: _halamanMasuk,
              perPage: _perHalaman,
              onPageChanged: (page) => setState(() => _halamanMasuk = page),
              onPerPageChanged: (value) => setState(() {
                _perHalaman = value;
                _resetHalaman();
              }),
            ),
            _TabArus(
              tipe: 'keluar',
              currentPage: _halamanKeluar,
              perPage: _perHalaman,
              onPageChanged: (page) => setState(() => _halamanKeluar = page),
              onPerPageChanged: (value) => setState(() {
                _perHalaman = value;
                _resetHalaman();
              }),
            ),
            _TabRiwayat(
              currentPage: _halamanRiwayat,
              perPage: _perHalaman,
              onPageChanged: (page) => setState(() => _halamanRiwayat = page),
              onPerPageChanged: (value) => setState(() {
                _perHalaman = value;
                _resetHalaman();
              }),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab Kas/Bank: daftar akun + total saldo + tambah akun.
class _TabAkun extends ConsumerWidget {
  const _TabAkun();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(cashAccountsProvider);
    return accountsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Gagal memuat akun: $error')),
      data: (accounts) {
        final total = accounts.fold<int>(0, (sum, a) => sum + a.saldo);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Saldo (semua akun)'),
                    Text(
                      formatRupiah(total),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: total < 0 ? Colors.red : null,
                      ),
                    ),
                    if (total < 0)
                      const Text(
                        'Total saldo negatif — kas keluar lebih besar '
                        'dari kas masuk sejauh ini.',
                        style: TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Saldo kas boleh negatif. Aplikasi hanya memberi '
              'peringatan bila saldo akun tidak mencukupi, transaksi '
              'tetap bisa disimpan.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
            for (final akun in accounts)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: const Icon(Icons.account_balance_outlined),
                  title: Text(akun.nama),
                  subtitle: akun.saldo < 0
                      ? const Text(
                          'Saldo negatif',
                          style: TextStyle(color: Colors.red),
                        )
                      : null,
                  trailing: Text(
                    formatRupiah(akun.saldo),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: akun.saldo < 0 ? Colors.red : null,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _tambahAkun(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Akun Kas/Bank'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _tambahAkun(BuildContext context, WidgetRef ref) async {
    final namaController = TextEditingController();
    final saldoController = TextEditingController(text: '0');
    final formKey = GlobalKey<FormState>();
    final simpan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Akun Kas/Bank'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: namaController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Akun *',
                  hintText: 'Contoh: Bank BCA',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama akun wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: saldoController,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'Saldo Awal (Rp)',
                  hintText: '0 bila baru dibuka',
                ),
                validator: (value) {
                  final jumlah =
                      int.tryParse(
                        value?.replaceAll(RegExp(r'[^0-9]'), '') ?? '',
                      ) ??
                      0;
                  if (jumlah < 0) return 'Saldo awal tidak boleh negatif.';
                  return null;
                },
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
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (simpan != true) return;
    try {
      await ref
          .read(databaseProvider)
          .insertCashAccount(
            nama: namaController.text,
            saldoAwal:
                int.tryParse(
                  saldoController.text.replaceAll(RegExp(r'[^0-9]'), ''),
                ) ??
                0,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Akun tersimpan.')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menyimpan akun: $e')));
      }
    }
  }
}

/// Tab Pemasukan / Pengeluaran: tombol form + daftar arus kas tipe itu.
class _TabArus extends ConsumerWidget {
  const _TabArus({
    required this.tipe,
    required this.currentPage,
    required this.perPage,
    required this.onPageChanged,
    required this.onPerPageChanged,
  });

  final String tipe;
  final int currentPage;
  final int perPage;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPerPageChanged;

  bool get _isMasuk => tipe == 'masuk';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movementsAsync = ref.watch(cashMovementsProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CashMovementFormPage(tipe: tipe),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: Text(
                _isMasuk ? 'Catat Pemasukan Lainnya' : 'Catat Pengeluaran',
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            _isMasuk
                ? 'Pemasukan manual di sini tidak termasuk penjualan tunai '
                      'dan terima piutang — keduanya sudah tercatat otomatis.'
                : 'Pengeluaran manual. Pembelian tunai dan bayar hutang '
                      'sudah tercatat otomatis, jangan dicatat lagi di sini.',
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
        Expanded(
          child: movementsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) =>
                Center(child: Text('Gagal memuat data: $error')),
            data: (movements) {
              final daftar = movements.where((m) => m.tipe == tipe).toList();
              if (daftar.isEmpty) {
                return EmptyState(
                  icon: _isMasuk
                      ? Icons.arrow_circle_up_outlined
                      : Icons.arrow_circle_down_outlined,
                  title: _isMasuk
                      ? 'Belum ada pemasukan'
                      : 'Belum ada pengeluaran',
                  message: _isMasuk
                      ? 'Pemasukan lainnya akan tampil di sini.'
                      : 'Pengeluaran akan tampil di sini.',
                );
              }
              final totalHalaman = hitungTotalHalaman(daftar.length, perPage);
              final halamanAktif = currentPage.clamp(1, totalHalaman);
              final tampil = daftar
                  .skip((halamanAktif - 1) * perPage)
                  .take(perPage)
                  .toList();
              return Column(
                children: [
                  Expanded(child: _DaftarGerakan(movements: tampil)),
                  PaginationControls(
                    currentPage: halamanAktif,
                    totalPages: totalHalaman,
                    onPageChanged: onPageChanged,
                    perPage: perPage,
                    onPerPageChanged: onPerPageChanged,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Tab Riwayat: seluruh pergerakan kas + saldo berjalan.
class _TabRiwayat extends ConsumerWidget {
  const _TabRiwayat({
    required this.currentPage,
    required this.perPage,
    required this.onPageChanged,
    required this.onPerPageChanged,
  });

  final int currentPage;
  final int perPage;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPerPageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movementsAsync = ref.watch(cashMovementsProvider);
    final accountsAsync = ref.watch(cashAccountsProvider);
    return movementsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Gagal memuat riwayat: $error')),
      data: (movements) {
        if (movements.isEmpty) {
          return const EmptyState(
            icon: Icons.history_outlined,
            title: 'Belum ada pergerakan kas',
            message:
                'Penjualan, pembelian, pembayaran hutang/piutang, '
                'serta pemasukan dan pengeluaran akan tercatat di sini.',
          );
        }
        // Saldo berjalan (total semua akun): dihitung mundur dari
        // saldo saat ini — saldo awal = saldo sekarang dikurangi
        // seluruh pergerakan yang tercatat.
        final accounts = accountsAsync.valueOrNull ?? [];
        final totalSekarang = accounts.fold<int>(0, (sum, a) => sum + a.saldo);
        final terlamaDulu = movements.toList().reversed.toList();
        final totalPergerakan = terlamaDulu.fold<int>(
          0,
          (sum, m) => sum + (m.tipe == 'masuk' ? m.jumlah : -m.jumlah),
        );
        var saldoBerjalan = totalSekarang - totalPergerakan;
        final saldoSesudah = <int, int>{};
        for (final m in terlamaDulu) {
          saldoBerjalan += m.tipe == 'masuk' ? m.jumlah : -m.jumlah;
          saldoSesudah[m.id] = saldoBerjalan;
        }
        final totalHalaman = hitungTotalHalaman(movements.length, perPage);
        final halamanAktif = currentPage.clamp(1, totalHalaman);
        final tampil = movements
            .skip((halamanAktif - 1) * perPage)
            .take(perPage)
            .toList();
        return Column(
          children: [
            Expanded(
              child: _DaftarGerakan(
                movements: tampil,
                saldoSesudah: saldoSesudah,
              ),
            ),
            PaginationControls(
              currentPage: halamanAktif,
              totalPages: totalHalaman,
              onPageChanged: onPageChanged,
              perPage: perPage,
              onPerPageChanged: onPerPageChanged,
            ),
          ],
        );
      },
    );
  }
}

/// Daftar pergerakan kas (dipakai tab Pemasukan, Pengeluaran, Riwayat).
class _DaftarGerakan extends ConsumerWidget {
  const _DaftarGerakan({required this.movements, this.saldoSesudah});

  final List<CashMovement> movements;

  /// Saldo berjalan sesudah pergerakan ini (hanya di tab Riwayat).
  final Map<int, int>? saldoSesudah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(cashAccountsProvider);
    final accounts = accountsAsync.valueOrNull;
    final namaAkun = <int, String>{
      for (final a in accounts ?? []) a.id: a.nama,
    };
    return ListView.builder(
      itemCount: movements.length,
      itemBuilder: (context, index) {
        final m = movements[index];
        final masuk = m.tipe == 'masuk';
        final saldo = saldoSesudah?[m.id];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: Icon(
              masuk
                  ? Icons.arrow_circle_up_outlined
                  : Icons.arrow_circle_down_outlined,
              color: masuk ? Colors.green : Colors.red,
            ),
            title: Text(labelKategoriKas(m.kategori)),
            subtitle: Text(
              '${namaAkun[m.akunId] ?? 'Akun #${m.akunId}'} • '
              '${m.tanggal.day}/${m.tanggal.month}/${m.tanggal.year}'
              '${m.referensi != null ? ' • ${m.referensi}' : ''}'
              '${m.catatan != null ? '\n${m.catatan}' : ''}'
              '${saldo != null ? '\nSaldo: ${formatRupiah(saldo)}' : ''}',
            ),
            isThreeLine: m.catatan != null || saldo != null,
            trailing: Text(
              '${masuk ? '+' : '-'}${formatRupiah(m.jumlah)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: masuk ? Colors.green : Colors.red,
              ),
            ),
          ),
        );
      },
    );
  }
}
