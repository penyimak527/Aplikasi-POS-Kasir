import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import 'cart.dart';

/// State keranjang Kasir yang dibagikan antara halaman Kasir dan
/// lembar pembayaran.
class CartNotifier extends Notifier<Cart> {
  @override
  Cart build() => Cart();

  /// Tambah produk. Mengembalikan `false` bila stok tidak mencukupi.
  bool add(Product product, [double jumlah = 1]) {
    final cart = Cart(state.items);
    final ok = cart.add(product, jumlah);
    if (ok) state = cart;
    return ok;
  }

  /// Ubah jumlah. Mengembalikan `false` bila stok tidak mencukupi.
  bool setJumlah(int productId, double jumlah) {
    final cart = Cart(state.items);
    final ok = cart.setJumlah(productId, jumlah);
    if (ok) state = cart;
    return ok;
  }

  void remove(int productId) {
    final cart = Cart(state.items)..remove(productId);
    state = cart;
  }

  void clear() {
    state = Cart();
  }
}

final cartProvider = NotifierProvider<CartNotifier, Cart>(CartNotifier.new);
