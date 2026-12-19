import 'package:flutter/material.dart';

/// Label status hutang/piutang.
String labelStatusHutang(String status) {
  return switch (status) {
    'lunas' => 'Lunas',
    'belum_lunas' => 'Belum Lunas',
    'batal' => 'Batal',
    _ => status,
  };
}

/// Warna chip status hutang/piutang.
Color warnaStatusHutang(String status, ColorScheme colorScheme) {
  return switch (status) {
    'lunas' => Colors.green,
    'belum_lunas' => Colors.orange,
    _ => colorScheme.onSurfaceVariant,
  };
}

/// Kategori pemasukan manual (Pemasukan Lainnya).
const kategoriPemasukan = [
  'Lainnya',
  'Penjualan Lain',
  'Modal Pemilik',
  'Bunga Bank',
];

/// Kategori pengeluaran (sesuai konsep Tahap 5).
const kategoriPengeluaran = [
  'Listrik',
  'Sewa',
  'Bahan Baku',
  'Gaji',
  'Lainnya',
];

/// Label kategori pergerakan kas (otomatis + manual).
String labelKategoriKas(String? kategori) {
  return switch (kategori) {
    'penjualan' => 'Penjualan',
    'pembelian' => 'Pembelian',
    'retur_penjualan' => 'Retur Penjualan',
    'retur_pembelian' => 'Retur Pembelian',
    'pembatalan_penjualan' => 'Pembatalan Penjualan',
    'bayar_hutang' => 'Bayar Hutang',
    'terima_piutang' => 'Terima Piutang',
    'listrik' => 'Listrik',
    'sewa' => 'Sewa',
    'bahan_baku' => 'Bahan Baku',
    'gaji' => 'Gaji',
    'lainnya' => 'Lainnya',
    'penjualan_lain' => 'Penjualan Lain',
    'modal_pemilik' => 'Modal Pemilik',
    'bunga_bank' => 'Bunga Bank',
    null => 'Lainnya',
    _ => kategori,
  };
}

/// Nilai kategori yang disimpan di database (huruf kecil + garis bawah).
String nilaiKategoriKas(String label) {
  return label.toLowerCase().replaceAll(' ', '_');
}
