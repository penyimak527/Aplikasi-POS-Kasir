/// Label kondisi retur penjualan (disimpan di tabel `returns`).
String labelKondisiRetur(String? kondisi) {
  return switch (kondisi) {
    'layak_jual' => 'Layak Jual',
    'rusak' => 'Rusak',
    'campuran' => 'Campuran',
    _ => kondisi ?? '-',
  };
}
