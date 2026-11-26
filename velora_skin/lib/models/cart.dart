// Keranjang belanja sederhana (singleton, state di memori)
import 'product.dart';

class CartItem {
  final Product product;
  int qty;
  CartItem(this.product, this.qty);

  int get subtotal => product.harga * qty;
}

class Cart {
  static final Cart instance = Cart._internal();
  Cart._internal();

  final List<CartItem> items = [];

  void add(Product product) {
    final idx = items.indexWhere((e) => e.product.id == product.id);
    if (idx >= 0) {
      items[idx].qty++;
    } else {
      items.add(CartItem(product, 1));
    }
  }

  void remove(Product product) {
    items.removeWhere((e) => e.product.id == product.id);
  }

  void clear() => items.clear();

  int get totalItems => items.fold(0, (sum, e) => sum + e.qty);
  int get totalHarga => items.fold(0, (sum, e) => sum + e.subtotal);
  bool get isEmpty => items.isEmpty;
}
