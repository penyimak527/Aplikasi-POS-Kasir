import 'dart:math';

import '../../data/database/app_database.dart';

/// Satu baris di keranjang Kasir.
class CartItem {
  const CartItem({required this.product, required this.jumlah});

  final Product product;
  final double jumlah;

  /// Subtotal baris ini (harga saat ini x jumlah), dibulatkan ke Rupiah.
  int get subtotal => (product.hargaJual * jumlah).round();

  CartItem copyWith({double? jumlah}) {
    return CartItem(product: product, jumlah: jumlah ?? this.jumlah);
  }
}

/// Logika keranjang murni (tanpa Flutter), supaya bisa diuji unit:
/// tambah, ubah jumlah, hapus, subtotal, diskon, total, kembalian.
class Cart {
  Cart([List<CartItem>? items]) : _items = List.of(items ?? const []);

  final List<CartItem> _items;

  List<CartItem> get items => List.unmodifiable(_items);

  int get jumlahItem => _items.fold(0, (total, item) => total + item.jumlah.toInt());

  bool get isEmpty => _items.isEmpty;

  /// Tambah produk ke keranjang. Mengembalikan `false` bila stok
  /// produk (selain jasa) tidak mencukupi.
  bool add(Product product, [double jumlah = 1]) {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    final jumlahBaru = (index >= 0 ? _items[index].jumlah : 0) + jumlah;
    if (product.jenis != JenisProduk.jasa && jumlahBaru > product.stok) {
      return false;
    }
    if (index >= 0) {
      _items[index] = _items[index].copyWith(jumlah: jumlahBaru);
    } else {
      _items.add(CartItem(product: product, jumlah: jumlah));
    }
    return true;
  }

  /// Ubah jumlah satu baris. Jumlah <= 0 menghapus baris tersebut.
  /// Mengembalikan `false` bila stok tidak mencukupi.
  bool setJumlah(int productId, double jumlah) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index < 0) return false;
    if (jumlah <= 0) {
      _items.removeAt(index);
      return true;
    }
    final product = _items[index].product;
    if (product.jenis != JenisProduk.jasa && jumlah > product.stok) {
      return false;
    }
    _items[index] = _items[index].copyWith(jumlah: jumlah);
    return true;
  }

  void remove(int productId) {
    _items.removeWhere((i) => i.product.id == productId);
  }

  void clear() => _items.clear();

  int get subtotal => _items.fold(0, (total, item) => total + item.subtotal);
}

/// Total yang harus dibayar: subtotal dikurangi diskon (minimal Rp 0).
int hitungTotal({required int subtotal, required int diskon}) {
  return max(0, subtotal - diskon);
}

/// Kembalian tunai: uang diterima dikurangi total (bisa negatif
/// bila uang kurang — pemanggil harus memvalidasi dulu).
int hitungKembalian({required int total, required int uangDiterima}) {
  return uangDiterima - total;
}
