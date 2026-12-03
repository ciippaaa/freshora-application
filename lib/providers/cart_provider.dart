import 'package:flutter/material.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get totalItems =>
      _items.values.fold(0, (total, item) => total + item.quantity);

  double get totalPrice =>
      _items.values.fold(0, (total, item) => total + item.subtotal);

  bool addToCart(Product product) {
    if (product.stock <= 0) return false;

    if (_items.containsKey(product.id)) {
      final item = _items[product.id]!;

      if (item.quantity >= product.stock) return false;

      item.quantity++;
    } else {
      _items[product.id] = CartItem(product: product);
    }

    notifyListeners();
    return true;
  }

  bool increase(int id) {
    final item = _items[id];
    if (item == null) return false;

    if (item.quantity >= item.product.stock) return false;

    item.quantity++;
    notifyListeners();
    return true;
  }

  void decrease(int id) {
    final item = _items[id];
    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(id);
    }

    notifyListeners();
  }

  void remove(int id) {
    _items.remove(id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
