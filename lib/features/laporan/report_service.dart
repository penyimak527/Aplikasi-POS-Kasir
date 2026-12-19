import 'package:drift/drift.dart';

import '../../core/utils/format_rupiah.dart';
import '../../data/database/app_database.dart';
import '../keuangan/kas_labels.dart';

/// Tahap 6 — Laporan.
///
/// Rumus Keuntungan (lihat juga README):
///   Keuntungan = Penjualan Bruto (subtotal penjualan selesai)
///                 − HPP (harga modal snapshot di sale_items × jumlah)
///                 − Diskon
///                 − Retur Penjualan (periode yang sama)
///                 − Pengeluaran manual (periode yang sama)
/// Penjualan yang dipakai hanya yang berstatus 'selesai'; penjualan
/// batal tidak dihitung, dan penjualan yang sudah diretur penuh
/// (status 'retur') tidak dihitung brutonya — nilai retur dihitung
/// terpisah sebagai pengurang. Pengeluaran yang dipakai hanya
/// pencatatan manual lewat Keuangan (kategori Listrik, Sewa,
/// Bahan Baku, Gaji, Lainnya); pembelian tunai, bayar hutang, dan
/// retur TIDAK dihitung lagi sebagai pengeluaran supaya tidak
/// tercatat ganda (pembelian sudah tercermin lewat HPP saat
/// barangnya terjual).

/// Jenis laporan yang tersedia.
enum JenisLaporan {
  penjualan,
  pembelian,
  retur,
  stok,
  hutang,
  piutang,
  keuntungan,
  kas,
}

extension JenisLaporanLabel on JenisLaporan {
  String get label => switch (this) {
    JenisLaporan.penjualan => 'Penjualan',
    JenisLaporan.pembelian => 'Pembelian',
    JenisLaporan.retur => 'Retur',
    JenisLaporan.stok => 'Stok',
    JenisLaporan.hutang => 'Hutang',
    JenisLaporan.piutang => 'Piutang',
    JenisLaporan.keuntungan => 'Keuntungan',
    JenisLaporan.kas => 'Kas',
  };
}

/// Pilihan periode laporan.
enum PeriodeLaporan { hariIni, mingguIni, bulanIni, tahunIni, kustom }

extension PeriodeLaporanLabel on PeriodeLaporan {
  String get label => switch (this) {
    PeriodeLaporan.hariIni => 'Hari Ini',
    PeriodeLaporan.mingguIni => 'Minggu Ini',
    PeriodeLaporan.bulanIni => 'Bulan Ini',
    PeriodeLaporan.tahunIni => 'Tahun Ini',
    PeriodeLaporan.kustom => 'Rentang Tanggal',
  };
}

/// Rentang tanggal (inklusif) untuk satu periode.
/// Minggu dimulai hari Senin. Untuk [PeriodeLaporan.kustom],
/// [mulai] dan [akhir] wajib diisi.
({DateTime mulai, DateTime akhir}) rentangPeriode(
  PeriodeLaporan periode, {
  DateTime? mulai,
  DateTime? akhir,
  DateTime? sekarang,
}) {
  final now = sekarang ?? DateTime.now();
  final hariIni = DateTime(now.year, now.month, now.day);
  final akhirHari = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
  return switch (periode) {
    PeriodeLaporan.hariIni => (mulai: hariIni, akhir: akhirHari),
    PeriodeLaporan.mingguIni => (
      mulai: hariIni.subtract(Duration(days: now.weekday - 1)),
      akhir: akhirHari,
    ),
    PeriodeLaporan.bulanIni => (
      mulai: DateTime(now.year, now.month, 1),
      akhir: akhirHari,
    ),
    PeriodeLaporan.tahunIni => (
      mulai: DateTime(now.year, 1, 1),
      akhir: akhirHari,
    ),
    PeriodeLaporan.kustom => (
      mulai: mulai ?? hariIni,
      akhir: akhir ?? akhirHari,
    ),
  };
}

/// Satu baris ringkasan laporan: label + nilai tampilan.
/// [isRupiah] menandai nilai berupa nominal Rupiah (untuk ekspor).
class RingkasanItem {
  const RingkasanItem(this.label, this.nilai, {this.isRupiah = false});

  final String label;
  final String nilai;
  final bool isRupiah;
}

/// Hasil satu laporan: ringkasan angka + tabel baris.
/// [baris] berisi sel teks sebaris dengan [kolom]; sel Rupiah
/// memakai format "Rp ..." supaya tampil sama di PDF dan Excel.
class ReportData {
  const ReportData({
    required this.jenis,
    required this.mulai,
    required this.akhir,
    required this.ringkasan,
    required this.kolom,
    required this.baris,
    this.catatan,
  });

  final JenisLaporan jenis;
  final DateTime mulai;
  final DateTime akhir;
  final List<RingkasanItem> ringkasan;
  final List<String> kolom;
  final List<List<String>> baris;

  /// Penjelasan singkat (misalnya rumus atau batasan laporan).
  final String? catatan;

  String get judul => jenis.label;
}

/// Kategori pergerakan kas yang dihitung sebagai pengeluaran
/// manual di laporan Keuntungan (nilai tersimpan huruf kecil).
const kategoriPengeluaranManual = {
  'listrik',
  'sewa',
  'bahan_baku',
  'gaji',
  'lainnya',
};

String _tanggalSingkat(DateTime tanggal) {
  final hari = tanggal.day.toString().padLeft(2, '0');
  final bulan = tanggal.month.toString().padLeft(2, '0');
  return '$hari/$bulan/${tanggal.year}';
}

/// Susun satu laporan dari database untuk rentang [mulai]–[akhir].
/// Laporan Stok, Hutang, dan Piutang menampilkan kondisi saat ini
/// (bukan per periode), karena tabelnya tidak menyimpan riwayat
/// perubahan saldo/stok per tanggal.
Future<ReportData> buildReport(
  AppDatabase db,
  JenisLaporan jenis,
  DateTime mulai,
  DateTime akhir,
) async {
  return switch (jenis) {
    JenisLaporan.penjualan => _laporanPenjualan(db, mulai, akhir),
    JenisLaporan.pembelian => _laporanPembelian(db, mulai, akhir),
    JenisLaporan.retur => _laporanRetur(db, mulai, akhir),
    JenisLaporan.stok => _laporanStok(db, mulai, akhir),
    JenisLaporan.hutang => _laporanHutang(db, mulai, akhir, 'hutang'),
    JenisLaporan.piutang => _laporanHutang(db, mulai, akhir, 'piutang'),
    JenisLaporan.keuntungan => _laporanKeuntungan(db, mulai, akhir),
    JenisLaporan.kas => _laporanKas(db, mulai, akhir),
  };
}

Future<List<Sale>> _penjualanSelesai(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
) async {
  return (db.select(db.sales)
        ..where((s) => s.status.equals('selesai'))
        ..where((s) => s.tanggal.isBiggerOrEqualValue(mulai))
        ..where((s) => s.tanggal.isSmallerOrEqualValue(akhir))
        ..orderBy([
          (s) => OrderingTerm(expression: s.tanggal, mode: OrderingMode.desc),
        ]))
      .get();
}

/// HPP penjualan selesai di periode: jumlah harga modal snapshot
/// di sale_items. Penjualan lama yang dibuat sebelum Tahap 6
/// (kolom harga_modal belum ada) memakai nilai 0 dari migrasi —
/// HPP-nya jadi lebih kecil dari seharusnya; lihat catatan di
/// laporan Keuntungan.
Future<int> _hppPenjualan(
  AppDatabase db,
  List<Sale> penjualan,
) async {
  var hpp = 0;
  for (final sale in penjualan) {
    final items = await db.getSaleItems(sale.id);
    for (final item in items) {
      hpp += (item.hargaModal * item.jumlah).round();
    }
  }
  return hpp;
}

Future<int> _totalReturPenjualan(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
) async {
  final returs = await (db.select(db.returns)
        ..where((r) => r.tanggal.isBiggerOrEqualValue(mulai))
        ..where((r) => r.tanggal.isSmallerOrEqualValue(akhir)))
      .get();
  return returs.fold<int>(0, (sum, r) => sum + r.total);
}

Future<int> _pengeluaranManual(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
) async {
  final movements = await (db.select(db.cashMovements)
        ..where((m) => m.tipe.equals('keluar'))
        ..where((m) => m.tanggal.isBiggerOrEqualValue(mulai))
        ..where((m) => m.tanggal.isSmallerOrEqualValue(akhir)))
      .get();
  return movements
      .where((m) => kategoriPengeluaranManual.contains(m.kategori))
      .fold<int>(0, (sum, m) => sum + m.jumlah);
}

/// Keuntungan hari ini (angka mentah, Rupiah) dengan rumus yang sama
/// seperti [_laporanKeuntungan]: Penjualan Bruto − HPP − Diskon
/// − Retur Penjualan − Pengeluaran manual. Dipakai kartu
/// "Estimasi Keuntungan" di Beranda. Penjualan lama sebelum Tahap 6
/// tidak punya snapshot HPP (HPP 0) sehingga keuntungannya tampak
/// lebih besar — sama seperti catatan di laporan Keuntungan.
Future<int> keuntunganHariIni(AppDatabase db, {DateTime? sekarang}) async {
  final now = sekarang ?? DateTime.now();
  final mulai = DateTime(now.year, now.month, now.day);
  final akhir = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
  final penjualan = await _penjualanSelesai(db, mulai, akhir);
  final bruto = penjualan.fold<int>(0, (s, p) => s + p.subtotal);
  final diskon = penjualan.fold<int>(0, (s, p) => s + p.diskon);
  final hpp = await _hppPenjualan(db, penjualan);
  final retur = await _totalReturPenjualan(db, mulai, akhir);
  final pengeluaran = await _pengeluaranManual(db, mulai, akhir);
  return bruto - hpp - diskon - retur - pengeluaran;
}

Future<ReportData> _laporanPenjualan(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
) async {
  final penjualan = await _penjualanSelesai(db, mulai, akhir);
  final bruto = penjualan.fold<int>(0, (s, p) => s + p.subtotal);
  final diskon = penjualan.fold<int>(0, (s, p) => s + p.diskon);
  final total = penjualan.fold<int>(0, (s, p) => s + p.total);
  return ReportData(
    jenis: JenisLaporan.penjualan,
    mulai: mulai,
    akhir: akhir,
    ringkasan: [
      RingkasanItem('Jumlah Transaksi', '${penjualan.length}'),
      RingkasanItem('Penjualan Bruto', formatRupiah(bruto), isRupiah: true),
      RingkasanItem('Diskon', formatRupiah(diskon), isRupiah: true),
      RingkasanItem('Total Penjualan', formatRupiah(total), isRupiah: true),
    ],
    kolom: const ['Nomor', 'Tanggal', 'Metode', 'Total'],
    baris: penjualan
        .map((s) => [
              s.nomor,
              _tanggalSingkat(s.tanggal),
              labelMetodeKasir(s.metode),
              formatRupiah(s.total),
            ])
        .toList(),
    catatan: 'Hanya penjualan berstatus Selesai. Penjualan batal '
        'dan yang sudah diretur penuh tidak dihitung.',
  );
}

/// Label metode bayar untuk laporan (sama dengan struk).
String labelMetodeKasir(String metode) {
  return switch (metode) {
    'tunai' => 'Tunai',
    'transfer' => 'Transfer',
    'qris' => 'QRIS',
    'kredit' => 'Kredit',
    _ => metode,
  };
}

Future<ReportData> _laporanPembelian(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
) async {
  final pembelian = await (db.select(db.purchases)
        ..where((p) => p.tanggal.isBiggerOrEqualValue(mulai))
        ..where((p) => p.tanggal.isSmallerOrEqualValue(akhir))
        ..orderBy([
          (p) => OrderingTerm(expression: p.tanggal, mode: OrderingMode.desc),
        ]))
      .get();
  final total = pembelian.fold<int>(0, (s, p) => s + p.total);
  final tunai = pembelian
      .where((p) => p.metode == 'tunai')
      .fold<int>(0, (s, p) => s + p.total);
  final kredit = total - tunai;
  return ReportData(
    jenis: JenisLaporan.pembelian,
    mulai: mulai,
    akhir: akhir,
    ringkasan: [
      RingkasanItem('Jumlah Pembelian', '${pembelian.length}'),
      RingkasanItem('Total Pembelian', formatRupiah(total), isRupiah: true),
      RingkasanItem('Tunai', formatRupiah(tunai), isRupiah: true),
      RingkasanItem('Kredit', formatRupiah(kredit), isRupiah: true),
    ],
    kolom: const ['Nomor', 'Tanggal', 'Metode', 'Total'],
    baris: pembelian
        .map((p) => [
              p.nomor,
              _tanggalSingkat(p.tanggal),
              labelMetodeKasir(p.metode),
              formatRupiah(p.total),
            ])
        .toList(),
  );
}

Future<ReportData> _laporanRetur(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
) async {
  final returJual = await (db.select(db.returns)
        ..where((r) => r.tanggal.isBiggerOrEqualValue(mulai))
        ..where((r) => r.tanggal.isSmallerOrEqualValue(akhir))
        ..orderBy([
          (r) => OrderingTerm(expression: r.tanggal, mode: OrderingMode.desc),
        ]))
      .get();
  final returBeli = await (db.select(db.purchaseReturns)
        ..where((r) => r.tanggal.isBiggerOrEqualValue(mulai))
        ..where((r) => r.tanggal.isSmallerOrEqualValue(akhir))
        ..orderBy([
          (r) => OrderingTerm(expression: r.tanggal, mode: OrderingMode.desc),
        ]))
      .get();
  final totalJual = returJual.fold<int>(0, (s, r) => s + r.total);
  final totalBeli = returBeli.fold<int>(0, (s, r) => s + r.total);
  final baris = <List<String>>[
    for (final r in returJual)
      ['Retur Penjualan', _tanggalSingkat(r.tanggal), formatRupiah(r.total)],
    for (final r in returBeli)
      ['Retur Pembelian', _tanggalSingkat(r.tanggal), formatRupiah(r.total)],
  ];
  return ReportData(
    jenis: JenisLaporan.retur,
    mulai: mulai,
    akhir: akhir,
    ringkasan: [
      RingkasanItem('Retur Penjualan', '${returJual.length} transaksi'),
      RingkasanItem('Nilai Retur Penjualan', formatRupiah(totalJual), isRupiah: true),
      RingkasanItem('Retur Pembelian', '${returBeli.length} transaksi'),
      RingkasanItem('Nilai Retur Pembelian', formatRupiah(totalBeli), isRupiah: true),
    ],
    kolom: const ['Jenis Retur', 'Tanggal', 'Nilai'],
    baris: baris,
  );
}

Future<ReportData> _laporanStok(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
) async {
  final products = await (db.select(db.products)
        ..where((p) => p.aktif.equals(true))
        ..where((p) => p.jenis.equals(JenisProduk.jasa).not())
        ..orderBy([(p) => OrderingTerm(expression: p.nama)]))
      .get();
  var nilaiStok = 0;
  var menipis = 0;
  for (final p in products) {
    nilaiStok += (p.hargaModal * p.stok).round();
    if (p.stok <= p.stokMinimum) menipis++;
  }
  return ReportData(
    jenis: JenisLaporan.stok,
    mulai: mulai,
    akhir: akhir,
    ringkasan: [
      RingkasanItem('Jumlah Produk', '${products.length}'),
      RingkasanItem('Nilai Stok (harga modal)', formatRupiah(nilaiStok),
          isRupiah: true),
      RingkasanItem('Stok Menipis', '$menipis produk'),
    ],
    kolom: const ['Produk', 'Stok', 'Satuan', 'Harga Modal', 'Nilai Stok'],
    baris: products
        .map((p) => [
              p.nama,
              p.stok == p.stok.truncateToDouble()
                  ? '${p.stok.toInt()}'
                  : '${p.stok}',
              p.satuan,
              formatRupiah(p.hargaModal),
              formatRupiah((p.hargaModal * p.stok).round()),
            ])
        .toList(),
    catatan: 'Stok menampilkan kondisi saat ini, bukan per periode. '
        'Jasa tidak memakai stok dan tidak ditampilkan.',
  );
}

Future<ReportData> _laporanHutang(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
  String tipe,
) async {
  final isHutang = tipe == 'hutang';
  final jenis = isHutang ? JenisLaporan.hutang : JenisLaporan.piutang;
  final debts = await (db.select(db.debts)
        ..where((d) => d.tipe.equals(tipe))
        ..orderBy([(d) => OrderingTerm(expression: d.id, mode: OrderingMode.desc)]))
      .get();
  final suppliers = await db.select(db.suppliers).get();
  final customers = await db.select(db.customers).get();
  String namaKontak(Debt debt) {
    if (debt.kontakId == null) return '-';
    if (isHutang) {
      return suppliers
          .where((s) => s.id == debt.kontakId)
          .firstOrNull
          ?.nama ?? 'Supplier #${debt.kontakId}';
    }
    return customers
        .where((c) => c.id == debt.kontakId)
        .firstOrNull
        ?.nama ?? 'Pelanggan #${debt.kontakId}';
  }

  final total = debts.fold<int>(0, (s, d) => s + d.total);
  final dibayar = debts.fold<int>(0, (s, d) => s + d.sudahDibayar);
  final sisa = debts.fold<int>(0, (s, d) => s + d.sisa);
  final belumLunas =
      debts.where((d) => d.status == 'belum_lunas').length;
  return ReportData(
    jenis: jenis,
    mulai: mulai,
    akhir: akhir,
    ringkasan: [
      RingkasanItem('Jumlah ${isHutang ? 'Hutang' : 'Piutang'}',
          '${debts.length}'),
      RingkasanItem('Total', formatRupiah(total), isRupiah: true),
      RingkasanItem('Sudah Dibayar', formatRupiah(dibayar), isRupiah: true),
      RingkasanItem('Sisa', formatRupiah(sisa), isRupiah: true),
      RingkasanItem('Belum Lunas', '$belumLunas'),
    ],
    kolom: ['Nama', 'Total', 'Sudah Dibayar', 'Sisa', 'Status'],
    baris: debts
        .map((d) => [
              namaKontak(d),
              formatRupiah(d.total),
              formatRupiah(d.sudahDibayar),
              formatRupiah(d.sisa),
              labelStatusHutang(d.status),
            ])
        .toList(),
    catatan: 'Menampilkan seluruh ${isHutang ? 'hutang' : 'piutang'} '
        'yang tercatat (saldo saat ini), bukan hanya periode ini.',
  );
}

Future<ReportData> _laporanKeuntungan(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
) async {
  final penjualan = await _penjualanSelesai(db, mulai, akhir);
  final bruto = penjualan.fold<int>(0, (s, p) => s + p.subtotal);
  final diskon = penjualan.fold<int>(0, (s, p) => s + p.diskon);
  final hpp = await _hppPenjualan(db, penjualan);
  final retur = await _totalReturPenjualan(db, mulai, akhir);
  final pengeluaran = await _pengeluaranManual(db, mulai, akhir);
  final keuntungan = bruto - hpp - diskon - retur - pengeluaran;
  // HPP per penjualan untuk kolom tabel.
  final hppPerPenjualan = <int, int>{};
  for (final sale in penjualan) {
    final items = await db.getSaleItems(sale.id);
    hppPerPenjualan[sale.id] = items.fold<int>(
      0,
      (sum, item) => sum + (item.hargaModal * item.jumlah).round(),
    );
  }
  return ReportData(
    jenis: JenisLaporan.keuntungan,
    mulai: mulai,
    akhir: akhir,
    ringkasan: [
      RingkasanItem('Penjualan Bruto', formatRupiah(bruto), isRupiah: true),
      RingkasanItem('HPP (Harga Modal)', formatRupiah(hpp), isRupiah: true),
      RingkasanItem('Diskon', formatRupiah(diskon), isRupiah: true),
      RingkasanItem('Retur Penjualan', formatRupiah(retur), isRupiah: true),
      RingkasanItem('Pengeluaran', formatRupiah(pengeluaran), isRupiah: true),
      RingkasanItem('Keuntungan', formatRupiah(keuntungan), isRupiah: true),
    ],
    kolom: const ['Nomor', 'Tanggal', 'Bruto', 'HPP', 'Diskon', 'Total'],
    baris: [
      for (final s in penjualan)
        [
          s.nomor,
          _tanggalSingkat(s.tanggal),
          formatRupiah(s.subtotal),
          formatRupiah(hppPerPenjualan[s.id] ?? 0),
          formatRupiah(s.diskon),
          formatRupiah(s.total),
        ],
    ],
    catatan: 'Rumus: Keuntungan = Penjualan Bruto − HPP − Diskon '
        '− Retur Penjualan − Pengeluaran manual. HPP memakai '
        'snapshot harga modal saat penjualan; penjualan lama '
        'sebelum Tahap 6 tidak punya snapshot (HPP 0) sehingga '
        'keuntungannya tampak lebih besar.',
  );
}

Future<ReportData> _laporanKas(
  AppDatabase db,
  DateTime mulai,
  DateTime akhir,
) async {
  final movements = await (db.select(db.cashMovements)
        ..where((m) => m.tanggal.isBiggerOrEqualValue(mulai))
        ..where((m) => m.tanggal.isSmallerOrEqualValue(akhir))
        ..orderBy([
          (m) => OrderingTerm(expression: m.tanggal, mode: OrderingMode.desc),
        ]))
      .get();
  final masuk = movements
      .where((m) => m.tipe == 'masuk')
      .fold<int>(0, (s, m) => s + m.jumlah);
  final keluar = movements
      .where((m) => m.tipe == 'keluar')
      .fold<int>(0, (s, m) => s + m.jumlah);
  final akun = await db.select(db.cashAccounts).get();
  final saldoAkhir = akun.fold<int>(0, (s, a) => s + a.saldo);
  return ReportData(
    jenis: JenisLaporan.kas,
    mulai: mulai,
    akhir: akhir,
    ringkasan: [
      RingkasanItem('Uang Masuk', formatRupiah(masuk), isRupiah: true),
      RingkasanItem('Uang Keluar', formatRupiah(keluar), isRupiah: true),
      RingkasanItem('Selisih Periode', formatRupiah(masuk - keluar),
          isRupiah: true),
      RingkasanItem('Saldo Kas Saat Ini', formatRupiah(saldoAkhir), isRupiah: true),
    ],
    kolom: const ['Tanggal', 'Kategori', 'Tipe', 'Jumlah', 'Referensi'],
    baris: movements
        .map((m) => [
              _tanggalSingkat(m.tanggal),
              labelKategoriKas(m.kategori),
              m.tipe == 'masuk' ? 'Masuk' : 'Keluar',
              formatRupiah(m.jumlah),
              m.referensi ?? '-',
            ])
        .toList(),
    catatan: 'Saldo Kas Saat Ini adalah total saldo semua akun '
        'kas/bank sekarang, bukan saldo akhir periode.',
  );
}
