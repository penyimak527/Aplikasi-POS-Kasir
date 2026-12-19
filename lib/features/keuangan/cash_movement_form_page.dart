import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format_rupiah.dart';
import '../../core/utils/uang_input.dart';
import '../../data/database/database_provider.dart';
import 'kas_labels.dart';

/// Form Pemasukan Lainnya / Pengeluaran manual.
/// - 'masuk': akun, kategori pemasukan, jumlah, tanggal, catatan.
/// - 'keluar': akun, kategori pengeluaran (listrik, sewa, bahan
///   baku, gaji, lainnya), jumlah, tanggal, catatan.
/// Ini HANYA untuk pencatatan manual. Penjualan, pembelian, retur,
/// dan bayar hutang/piutang sudah mencatat kas sendiri — jangan
/// dicatat lagi di sini supaya tidak ada pencatatan ganda.
class CashMovementFormPage extends ConsumerStatefulWidget {
  const CashMovementFormPage({super.key, required this.tipe});

  /// 'masuk' (Pemasukan Lainnya) atau 'keluar' (Pengeluaran).
  final String tipe;

  @override
  ConsumerState<CashMovementFormPage> createState() =>
      _CashMovementFormPageState();
}

class _CashMovementFormPageState extends ConsumerState<CashMovementFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahController = TextEditingController();
  final _catatanController = TextEditingController();
  int? _akunId;
  late String _kategori;
  DateTime _tanggal = DateTime.now();
  bool _menyimpan = false;

  bool get _isMasuk => widget.tipe == 'masuk';

  List<String> get _kategoriPilihan =>
      _isMasuk ? kategoriPemasukan : kategoriPengeluaran;

  @override
  void initState() {
    super.initState();
    _kategori = _kategoriPilihan.first;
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
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (dipilih != null) setState(() => _tanggal = dipilih);
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(cashAccountsProvider);
    final accounts = accountsAsync.valueOrNull ?? [];
    final akunDefault = accounts
        .where((a) => a.nama == 'Kas')
        .firstOrNull ?? accounts.firstOrNull;
    _akunId ??= akunDefault?.id;
    final akunTerpilih = accounts
        .where((a) => a.id == _akunId)
        .firstOrNull;
    final jumlah = _parseJumlah(_jumlahController.text);
    final saldoTidakCukup = !_isMasuk &&
        akunTerpilih != null &&
        jumlah > 0 &&
        jumlah > akunTerpilih.saldo;
    // Akun untuk banner peringatan (non-null bila saldo tidak cukup).
    final akunPeringatan = saldoTidakCukup ? akunTerpilih : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isMasuk ? 'Pemasukan Lainnya' : 'Pengeluaran'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _akunId,
              decoration: const InputDecoration(
                labelText: 'Akun Kas/Bank *',
                prefixIcon: Icon(Icons.account_balance_outlined),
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
              onChanged: (value) => setState(() => _akunId = value),
              validator: (value) {
                if (value == null) return 'Pilih akun dulu.';
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori *',
                prefixIcon: Icon(Icons.label_outline),
              ),
              items: [
                for (final k in _kategoriPilihan)
                  DropdownMenuItem(value: k, child: Text(k)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _kategori = value);
              },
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
                if (_parseJumlah(value ?? '') <= 0) {
                  return 'Jumlah harus lebih dari 0.';
                }
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Tanggal'),
              subtitle: Text(
                '${_tanggal.day}/${_tanggal.month}/${_tanggal.year}',
              ),
              trailing: TextButton(
                onPressed: _pilihTanggal,
                child: const Text('Ubah'),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _catatanController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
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
                  'mencukupi pengeluaran ini. Pengeluaran tetap bisa '
                  'disimpan dan saldo boleh menjadi negatif.',
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      await ref.read(databaseProvider).recordCashMovement(
            akunId: _akunId!,
            tipe: widget.tipe,
            kategori: nilaiKategoriKas(_kategori),
            jumlah: _parseJumlah(_jumlahController.text),
            tanggal: _tanggal,
            catatan: _catatanController.text.trim().isEmpty
                ? null
                : _catatanController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isMasuk
                  ? 'Pemasukan tersimpan.'
                  : 'Pengeluaran tersimpan.',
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
