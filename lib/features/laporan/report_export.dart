import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'report_service.dart';

/// Tahap 6 — Ekspor laporan yang sedang ditampilkan ke PDF dan Excel.
///
/// [buildPdfBytes] dan [buildExcelBytes] murni (tidak menyentuh
/// file system) sehingga bisa diuji di VM: file yang terbentuk
/// harus tidak kosong, PDF diawali "%PDF", dan XLSX diawali "PK"
/// (format ZIP).

/// Font standar PDF (Helvetica) tidak mendukung karakter Unicode
/// seperti "—" (em dash) dan "−" (minus); ganti dengan "-" supaya
/// tidak hilang di file PDF.
String _pdfText(String teks) =>
    teks.replaceAll('—', '-').replaceAll('−', '-');

String _periodeLabel(ReportData report) {
  String tgl(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  return '${tgl(report.mulai)} - ${tgl(report.akhir)}';
}

/// Bangun file PDF laporan. Mengembalikan bytes PDF.
Future<Uint8List> buildPdfBytes(ReportData report) async {
  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Laporan ${report.judul}',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            'Periode: ${_periodeLabel(report)}',
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 8),
        ],
      ),
      footer: (context) => pw.Text(
        _pdfText('POS KASIR - Halaman ${context.pageNumber}'),
        style: const pw.TextStyle(fontSize: 10),
      ),
      build: (context) => [
        pw.Text(
          'Ringkasan',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400),
          children: [
            for (final item in report.ringkasan)
              pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(6),
                    child: pw.Text(item.label),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(6),
                    child: pw.Text(
                      item.nilai,
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                ],
              ),
          ],
        ),
        pw.SizedBox(height: 16),
        pw.Text(
          'Detail',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        if (report.baris.isEmpty)
          pw.Text('Belum ada data pada periode ini.')
        else
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColors.indigo100,
                ),
                children: [
                  for (final kolom in report.kolom)
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        kolom,
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                ],
              ),
              for (final baris in report.baris)
                pw.TableRow(
                  children: [
                    for (final sel in baris)
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(sel),
                      ),
                  ],
                ),
            ],
          ),
        if (report.catatan != null) ...[
          pw.SizedBox(height: 12),
          pw.Text(
            _pdfText('Catatan: ${report.catatan}'),
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ],
    ),
  );
  return doc.save();
}

/// Bangun file Excel (xlsx) laporan. Mengembalikan bytes XLSX.
Uint8List buildExcelBytes(ReportData report) {
  final excel = Excel.createExcel();
  final sheet = excel['Laporan'];
  sheet.appendRow([
    TextCellValue('Laporan ${report.judul}'),
  ]);
  sheet.appendRow([
    TextCellValue('Periode: ${_periodeLabel(report)}'),
  ]);
  sheet.appendRow([]);
  sheet.appendRow([TextCellValue('Ringkasan')]);
  for (final item in report.ringkasan) {
    sheet.appendRow([
      TextCellValue(item.label),
      TextCellValue(item.nilai),
    ]);
  }
  sheet.appendRow([]);
  sheet.appendRow([TextCellValue('Detail')]);
  sheet.appendRow([
    for (final kolom in report.kolom) TextCellValue(kolom),
  ]);
  for (final baris in report.baris) {
    sheet.appendRow([
      for (final sel in baris) TextCellValue(sel),
    ]);
  }
  if (report.catatan != null) {
    sheet.appendRow([]);
    sheet.appendRow([TextCellValue(_pdfText('Catatan: ${report.catatan}'))]);
  }
  final bytes = excel.encode();
  if (bytes == null) {
    throw StateError('Gagal membuat file Excel.');
  }
  return Uint8List.fromList(bytes);
}

/// Nama file ekspor, misalnya `laporan-penjualan-20261120.pdf`.
String namaFileEkspor(ReportData report, String ekstensi, {DateTime? now}) {
  final tanggal = now ?? DateTime.now();
  final stamp = '${tanggal.year}'
      '${tanggal.month.toString().padLeft(2, '0')}'
      '${tanggal.day.toString().padLeft(2, '0')}';
  final jenis = report.judul.toLowerCase().replaceAll(' ', '-');
  return 'laporan-$jenis-$stamp.$ekstensi';
}
