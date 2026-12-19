import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/data/database/app_database.dart';
import 'package:pos_kasir/features/kasir/cart.dart';

Product _produk({
  int id = 1,
  String nama = 'Roti Coklat',
  String jenis = JenisProduk.dagangan,
  int hargaJual = 5000,
  double stok = 10,
}) {
  return Product(
    id: id,
    nama: nama,
    jenis: jenis,
    satuan: 'Pcs',
    hargaModal: 3000,
    hargaJual: hargaJual,
    stok: stok,
    stokMinimum: 2,
    aktif: true,
    dibuatPada: DateTime(2026, 1, 1),
  );
}

void main() {
  test('tambah produk yang sama menaikkan jumlah, bukan baris baru', () {
    final cart = Cart();
    final roti = _produk();
    expect(cart.add(roti), isTrue);
    expect(cart.add(roti), isTrue);
    expect(cart.items.length, 1);
    expect(cart.items.first.jumlah, 2);
    expect(cart.subtotal, 10000);
  });

  test('subtotal dan total memperhitungkan diskon', () {
    final cart = Cart();
    cart.add(_produk(), 2); // 2 x 5000
    cart.add(_produk(id: 2, nama: 'Aqua', hargaJual: 4000), 1);
    expect(cart.subtotal, 14000);
    expect(hitungTotal(subtotal: cart.subtotal, diskon: 2000), 12000);
    // Diskon tidak boleh membuat total negatif.
    expect(hitungTotal(subtotal: cart.subtotal, diskon: 99999), 0);
  });

  test('jumlah 0 menghapus baris dari keranjang', () {
    final cart = Cart();
    final roti = _produk();
    cart.add(roti, 2);
    expect(cart.setJumlah(roti.id, 0), isTrue);
    expect(cart.isEmpty, isTrue);
  });

  test('stok membatasi jumlah barang dagangan', () {
    final cart = Cart();
    final gula = _produk(id: 3, nama: 'Gula 1 kg', stok: 2);
    expect(cart.add(gula, 2), isTrue);
    expect(cart.add(gula), isFalse); // sudah 2, stok habis
    expect(cart.items.first.jumlah, 2);
    expect(cart.setJumlah(gula.id, 5), isFalse);
    expect(cart.items.first.jumlah, 2);
  });

  test('jasa tidak dibatasi stok', () {
    final cart = Cart();
    final jasa = _produk(
      id: 4,
      nama: 'Jasa Fotokopi',
      jenis: JenisProduk.jasa,
      hargaJual: 500,
      stok: 0,
    );
    expect(cart.add(jasa, 100), isTrue);
    expect(cart.subtotal, 50000);
  });

  test('kembalian tunai dihitung dari uang diterima dikurangi total', () {
    expect(hitungKembalian(total: 14000, uangDiterima: 20000), 6000);
    expect(hitungKembalian(total: 14000, uangDiterima: 14000), 0);
    expect(hitungKembalian(total: 14000, uangDiterima: 10000), -4000);
  });
}
