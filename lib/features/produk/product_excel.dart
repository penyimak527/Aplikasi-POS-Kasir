import 'package:drift/drift.dart';
import 'package:excel/excel.dart';

import '../../data/database/app_database.dart';

/// Import produk dari Excel (fitur pembayaran v1, poin 12-14).
///
/// File Excel TIDAK disimpan ke aplikasi — hanya dibaca sekali,
/// datanya dimasukkan ke database produk. Template bisa diunduh
/// dari menu Produk; formatnya sama dengan yang dibaca di sini.
///
/// Kolom (baris pertama = header):
/// Nama, Kategori, Jenis, Satuan, Harga Jual, Harga Modal, Stok,
/// Stok Minimum, Kode/Barcode.
///
/// Aturan:
/// - Baris kosong dilewati diam-diam.
/// - Baris yang salah (nama kosong, harga jual bukan angka / <= 0,
///   jenis tidak dikenal) TIDAK membatalkan import: dicatat di
///   [HasilImportProduk.gagal] dengan nomor baris + alasan, baris
///   lain tetap masuk.
/// - Duplikat (Kode/Barcode sudah ada, atau nama sama bila tanpa
///   kode) dilewati dan dicatat di [HasilImportProduk.duplikat].
/// - Kategori yang belum ada dibuat otomatis.
const headerTemplateProduk = [
  'Nama',
  'Kategori',
  'Jenis',
  'Satuan',
  'Harga Jual',
  'Harga Modal',
  'Stok',
  'Stok Minimum',
  'Kode/Barcode',
];

/// Satu baris hasil parsing file Excel (sebelum cek duplikat).
class ProdukExcelRow {
  const ProdukExcelRow({
    required this.baris,
    this.nama,
    this.kategori,
    this.jenis = JenisProduk.dagangan,
    this.satuan = 'Pcs',
    this.hargaJual = 0,
    this.hargaModal = 0,
    this.stok = 0,
    this.stokMinimum = 0,
    this.kode,
    this.error,
  });

  /// Nomor baris di file Excel (baris 1 = header).
  final int baris;
  final String? nama;
  final String? kategori;
  final String jenis;
  final String satuan;
  final int hargaJual;
  final int hargaModal;
  final double stok;
  final double stokMinimum;
  final String? kode;

  /// Alasan baris tidak bisa dipakai, null bila baris valid.
  final String? error;
}

/// Ringkasan hasil import.
class HasilImportProduk {
  const HasilImportProduk({
    required this.berhasil,
    required this.gagal,
    required this.duplikat,
  });

  final int berhasil;

  /// Entri "Baris N: alasan".
  final List<String> gagal;

  /// Entri "Baris N: nama (alasan duplikat)".
  final List<String> duplikat;

  int get totalDiproses => berhasil + gagal.length + duplikat.length;
}

/// Bangun file template Excel produk (header + 2 baris contoh).
Uint8List buildTemplateProdukBytes() {
  final excel = Excel.createExcel();
  final sheet = excel['Produk'];
  sheet.appendRow([for (final h in headerTemplateProduk) TextCellValue(h)]);
  sheet.appendRow([
    TextCellValue('Roti Coklat'),
    TextCellValue('Roti'),
    TextCellValue('Barang'),
    TextCellValue('Pcs'),
    IntCellValue(5000),
    IntCellValue(3500),
    IntCellValue(10),
    IntCellValue(2),
    TextCellValue('8991234567890'),
  ]);
  sheet.appendRow([
    TextCellValue('Jasa Fotokopi'),
    TextCellValue(''),
    TextCellValue('Jasa'),
    TextCellValue('Lembar'),
    IntCellValue(500),
    IntCellValue(0),
    IntCellValue(0),
    IntCellValue(0),
    TextCellValue(''),
  ]);
  final bytes = excel.encode();
  if (bytes == null) {
    throw StateError('Gagal membuat template Excel.');
  }
  return Uint8List.fromList(bytes);
}

/// Teks polos dari sebuah [TextSpan] paket excel (termasuk
/// anak-anaknya bila sel berisi teks dengan beberapa gaya).
String _teksDariSpan(TextSpan span) {
  final buffer = StringBuffer();
  void kunjungi(TextSpan s) {
    if (s.text != null) buffer.write(s.text);
    s.children?.forEach(kunjungi);
  }

  kunjungi(span);
  return buffer.toString();
}

String _selKeTeks(Data? sel) {
  final nilai = sel?.value;
  if (nilai == null) return '';
  return switch (nilai) {
    TextCellValue(value: final t) => _teksDariSpan(t),
    IntCellValue(value: final n) => n.toString(),
    DoubleCellValue(value: final d) =>
      d == d.truncateToDouble() ? d.toInt().toString() : d.toString(),
    BoolCellValue(value: final b) => b.toString(),
    _ => nilai.toString(),
  };
}

int? _selKeInt(Data? sel) {
  final teks = _selKeTeks(sel).replaceAll(RegExp(r'[^0-9-]'), '');
  if (teks.isEmpty || teks == '-') return null;
  return int.tryParse(teks);
}

double? _selKeDouble(Data? sel) {
  final teks = _selKeTeks(sel)
      .replaceAll(RegExp(r'[^0-9,.-]'), '')
      .replaceAll(',', '.');
  if (teks.isEmpty || teks == '-' || teks == '.') return null;
  return double.tryParse(teks);
}

String? _petakanJenis(String teks) {
  switch (teks.toLowerCase()) {
    case '':
    case 'barang':
    case 'barang dagangan':
    case 'dagangan':
      return JenisProduk.dagangan;
    case 'produksi':
    case 'produk buatan sendiri':
    case 'buatan sendiri':
      return JenisProduk.produksi;
    case 'jasa':
      return JenisProduk.jasa;
    default:
      return null;
  }
}

/// Parse file Excel menjadi baris-baris produk. Tidak menyentuh
/// database — cek duplikat dilakukan di [importProdukExcel].
List<ProdukExcelRow> parseProdukExcel(Uint8List bytes) {
  final excel = Excel.decodeBytes(bytes);
  if (excel.tables.isEmpty) return [];
  // File baru dari createExcel() selalu punya sheet default "Sheet1"
  // yang kosong; pakai sheet pertama yang berisi baris.
  final sheet = excel.tables.values.firstWhere(
    (s) => s.rows.isNotEmpty,
    orElse: () => excel.tables.values.first,
  );
  final hasil = <ProdukExcelRow>[];
  for (var i = 0; i < sheet.rows.length; i++) {
    final barisExcel = i + 1;
    if (i == 0) continue; // Baris header.
    final sel = sheet.rows[i];
    String ambil(int kolom) =>
        kolom < sel.length ? _selKeTeks(sel[kolom]).trim() : '';
    if (sel.every(
      (s) => s == null || _selKeTeks(s).trim().isEmpty,
    )) {
      continue; // Baris kosong dilewati.
    }
    final nama = ambil(0);
    final jenisTeks = ambil(2);
    final jenis = _petakanJenis(jenisTeks);
    final hargaJual = _selKeInt(sel.length > 4 ? sel[4] : null);
    final hargaModal = _selKeInt(sel.length > 5 ? sel[5] : null) ?? 0;
    final stok = _selKeDouble(sel.length > 6 ? sel[6] : null) ?? 0;
    final stokMinimum = _selKeDouble(sel.length > 7 ? sel[7] : null) ?? 0;
    final kodeTeks = ambil(8);
    final kategoriTeks = ambil(1);
    final satuanTeks = ambil(3);

    String? error;
    if (nama.isEmpty) {
      error = 'Nama kosong.';
    } else if (jenis == null) {
      error = 'Jenis tidak dikenal: "$jenisTeks".';
    } else if (hargaJual == null) {
      error = 'Harga Jual bukan angka.';
    } else if (hargaJual <= 0) {
      error = 'Harga Jual harus lebih dari 0.';
    } else if (hargaModal < 0) {
      error = 'Harga Modal tidak boleh negatif.';
    } else if (stok < 0 || stokMinimum < 0) {
      error = 'Stok / Stok Minimum tidak boleh negatif.';
    }

    hasil.add(
      ProdukExcelRow(
        baris: barisExcel,
        nama: nama.isEmpty ? null : nama,
        kategori: kategoriTeks.isEmpty ? null : kategoriTeks,
        jenis: jenis ?? JenisProduk.dagangan,
        satuan: satuanTeks.isEmpty ? 'Pcs' : satuanTeks,
        hargaJual: hargaJual ?? 0,
        hargaModal: hargaModal,
        stok: jenis == JenisProduk.jasa ? 0 : stok,
        stokMinimum: stokMinimum,
        kode: kodeTeks.isEmpty ? null : kodeTeks,
        error: error,
      ),
    );
  }
  return hasil;
}

/// Import produk dari file Excel ke database. Mengembalikan ringkasan
/// (berhasil / gagal / duplikat). File Excel hanya dibaca — tidak
/// disimpan ke aplikasi.
Future<HasilImportProduk> importProdukExcel(
  AppDatabase db,
  Uint8List bytes,
) async {
  final baris = parseProdukExcel(bytes);
  final produkLama = await db.select(db.products).get();
  final kodeAda = {
    for (final p in produkLama)
      if (p.kode != null && p.kode!.isNotEmpty) p.kode!.toLowerCase(),
  };
  final namaAda = {
    for (final p in produkLama) p.nama.toLowerCase(),
  };
  final kategoriLama = await db.select(db.categories).get();
  final kategoriId = {
    for (final k in kategoriLama) k.nama.toLowerCase(): k.id,
  };

  var berhasil = 0;
  final gagal = <String>[];
  final duplikat = <String>[];

  for (final row in baris) {
    if (row.error != null) {
      gagal.add('Baris ${row.baris}: ${row.error}');
      continue;
    }
    final nama = row.nama!;
    if (row.kode != null &&
        kodeAda.contains(row.kode!.toLowerCase())) {
      duplikat.add(
        'Baris ${row.baris}: $nama (kode ${row.kode} sudah ada).',
      );
      continue;
    }
    if (row.kode == null && namaAda.contains(nama.toLowerCase())) {
      duplikat.add('Baris ${row.baris}: $nama (nama sudah ada).');
      continue;
    }
    int? kategoriIdFinal;
    if (row.kategori != null) {
      final kunci = row.kategori!.toLowerCase();
      kategoriIdFinal = kategoriId[kunci];
      kategoriIdFinal ??= await db.into(db.categories).insert(
        CategoriesCompanion.insert(nama: row.kategori!),
      );
      kategoriId[kunci] = kategoriIdFinal;
    }
    await db.insertProduct(
      ProductsCompanion.insert(
        nama: nama,
        kode: Value(row.kode),
        kategoriId: Value(kategoriIdFinal),
        jenis: Value(row.jenis),
        satuan: Value(row.satuan),
        hargaModal: Value(row.hargaModal),
        hargaJual: row.hargaJual,
        stok: Value(row.stok),
        stokMinimum: Value(row.stokMinimum),
        aktif: const Value(true),
      ),
    );
    if (row.kode != null) kodeAda.add(row.kode!.toLowerCase());
    namaAda.add(nama.toLowerCase());
    berhasil++;
  }

  return HasilImportProduk(
    berhasil: berhasil,
    gagal: gagal,
    duplikat: duplikat,
  );
}
