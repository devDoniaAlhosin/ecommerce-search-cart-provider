import 'package:flutter/foundation.dart';

import '../models/order.dart';
import '../services/database_helper.dart';

/// Loads placed orders from SQLite.
class OrderController extends ChangeNotifier {
  OrderController({DatabaseHelper? databaseHelper})
      : _db = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  List<Order> _orders = const [];
  bool _isLoading = false;
  String? _error;

  List<Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _orders.isEmpty;

  Future<void> loadOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _db.getOrders();
    } catch (e) {
      _error = e.toString();
      _orders = const [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Order?> getOrderById(int id) => _db.getOrderById(id);
}
