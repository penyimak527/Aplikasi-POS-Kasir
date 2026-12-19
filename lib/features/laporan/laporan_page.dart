import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/database/database_provider.dart';
import 'report_export.dart';
import 'report_service.dart';

/// Tahap 6 — Halaman Laporan.
///
/// Pilih periode (Hari Ini / Minggu Ini / Bulan Ini / Tahun Ini /
/// Rentang Tanggal) dan jenis laporan, lihat ringkasan angka dulu
/// baru daftar transaksi/item, lalu ekspor ke PDF atau Excel.
class LaporanPage extends ConsumerStatefulWidget {
  const LaporanPage({super.key});

  @override
  ConsumerState<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends ConsumerState<LaporanPage> {
  PeriodeLaporan _periode = PeriodeLaporan.bulanIni;
  JenisLaporan _jenis = JenisLaporan.penjualan;
  DateTime? _mulaiKustom;
  DateTime? _akhirKustom;
  bool _mengekspor = false;

  ({DateTime mulai, DateTime akhir}) get _rentang => rentangPeriode(
    _periode,
    mulai: _mulaiKustom,
    akhir: _akhirKustom == null
        ? null
        : DateTime(
            _akhirKustom!.year,
            _akhirKustom!.month,
            _akhirKustom!.day,
            23,
            59,
            59,
            999,
          ),
  );

  Future<void> _pilihTanggal({required bool isMulai}) async {
    final awal = isMulai
        ? _mulaiKustom ?? DateTime.now()
        : _akhirKustom ?? DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (hasil == null) return;
    setState(() {
      if (isMulai) {
        _mulaiKustom = hasil;
        if (_akhirKustom != null && _akhirKustom!.isBefore(hasil)) {
          _akhirKustom = hasil;
        }
      } else {
        _akhirKustom = hasil;
        if (_mulaiKustom != null && _mulaiKustom!.isAfter(hasil)) {
          _mulaiKustom = hasil;
        }
      }
    });
  }

  Future<void> _ekspor({required bool pdf}) async {
    if (_mengekspor) return;
    setState(() => _mengekspor = true);
    try {
      final db = ref.read(databaseProvider);
      final rentang = _rentang;
      final report = await buildReport(
        db,
        _jenis,
        rentang.mulai,
        rentang.akhir,
      );
      final bytes = pdf
          ? await buildPdfBytes(report)
          : buildExcelBytes(report);
      final ekstensi = pdf ? 'pdf' : 'xlsx';
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${namaFileEkspor(report, ekstensi)}');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Laporan ${report.judul} POS KASIR',
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File ${file.path.split('/').last} siap dibagikan.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ekspor gagal: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _mengekspor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(databaseProvider);
    final rentang = _rentang;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Ekspor PDF',
            onPressed: _mengekspor ? null : () => _ekspor(pdf: true),
          ),
          IconButton(
            icon: const Icon(Icons.table_chart_outlined),
            tooltip: 'Ekspor Excel',
            onPressed: _mengekspor ? null : () => _ekspor(pdf: false),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final periode in PeriodeLaporan.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(periode.label),
                        selected: _periode == periode,
                        onSelected: (_) =>
                            setState(() => _periode = periode),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_periode == PeriodeLaporan.kustom)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        _mulaiKustom == null
                            ? 'Tanggal mulai'
                            : '${_mulaiKustom!.day}/${_mulaiKustom!.month}/${_mulaiKustom!.year}',
                      ),
                      onPressed: () => _pilihTanggal(isMulai: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        _akhirKustom == null
                            ? 'Tanggal akhir'
                            : '${_akhirKustom!.day}/${_akhirKustom!.month}/${_akhirKustom!.year}',
                      ),
                      onPressed: () => _pilihTanggal(isMulai: false),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final jenis in JenisLaporan.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(jenis.label),
                        selected: _jenis == jenis,
                        onSelected: (_) => setState(() => _jenis = jenis),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Divider(height: 16),
          Expanded(
            child: FutureBuilder<ReportData>(
              future: buildReport(db, _jenis, rentang.mulai, rentang.akhir),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Gagal memuat laporan: ${snapshot.error}'),
                  );
                }
                final report = snapshot.data!;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    Card(
                      color: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Laporan ${report.judul}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Periode: ${_labelRentang(rentang)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const Divider(height: 20),
                            for (final item in report.ringkasan)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text(item.label)),
                                    Text(
                                      item.nilai,
                                      style: TextStyle(
                                        fontWeight:
                                            item.label == 'Keuntungan'
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: item.label == 'Keuntungan' &&
                                                item.nilai.contains('-')
                                            ? Theme.of(
                                                context,
                                              ).colorScheme.error
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (report.catatan != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        report.catatan!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      'Detail (${report.baris.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (report.baris.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Belum ada data pada periode ini.',
                          ),
                        ),
                      )
                    else
                      Card(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: [
                              for (final kolom in report.kolom)
                                DataColumn(label: Text(kolom)),
                            ],
                            rows: [
                              for (final baris in report.baris)
                                DataRow(
                                  cells: [
                                    for (final sel in baris)
                                      DataCell(Text(sel)),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _labelRentang(({DateTime mulai, DateTime akhir}) rentang) {
    String tgl(DateTime d) => '${d.day}/${d.month}/${d.year}';
    return '${tgl(rentang.mulai)} - ${tgl(rentang.akhir)}';
  }
}
