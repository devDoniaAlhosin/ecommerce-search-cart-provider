import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/database_helper.dart';

/// Manages shopping cart items and quantities.
class CartController extends ChangeNotifier {
  CartController({DatabaseHelper? databaseHelper})
      : _db = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _db;
  final List<CartItem> _items = [];
  bool _isPlacingOrder = false;

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isPlacingOrder => _isPlacingOrder;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.fold(0.0, (sum, item) => sum + item.lineTotal);

  void addToCart(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void increment(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    _items[index].quantity++;
    notifyListeners();
  }

  void decrement(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  void clearCart() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }

  /// Checkout: generate an [Order] from the cart, save via sqflite, clear cart.
  Future<Order> placeOrder({
    required String customerName,
    required String phone,
    required String address,
  }) async {
    if (_items.isEmpty) {
      throw StateError('Cart is empty.');
    }

    _isPlacingOrder = true;
    notifyListeners();

    try {
      final order = await _db.createOrderFromCart(
        _items,
        customerName: customerName.trim(),
        phone: phone.trim(),
        address: address.trim(),
      );
      _items.clear();
      return order;
    } finally {
      _isPlacingOrder = false;
      notifyListeners();
    }
  }
}
