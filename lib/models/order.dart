import 'cart_item.dart';

/// One line in a placed order (product snapshot at checkout time).
class OrderItem {
  const OrderItem({
    this.id,
    this.orderId,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  });

  final int? id;
  final int? orderId;
  final String productId;
  final String productName;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (orderId != null) 'orderId': orderId,
      'productId': productId,
      'productName': productName,
      'unitPrice': unitPrice,
      'quantity': quantity,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as int?,
      orderId: map['orderId'] as int?,
      productId: map['productId'] as String,
      productName: map['productName'] as String,
      unitPrice: (map['unitPrice'] as num).toDouble(),
      quantity: map['quantity'] as int,
    );
  }

  factory OrderItem.fromCartItem(CartItem cartItem) {
    return OrderItem(
      productId: cartItem.product.id,
      productName: cartItem.product.name,
      unitPrice: cartItem.product.price,
      quantity: cartItem.quantity,
    );
  }
}

/// A placed order generated from the cart at checkout.
class Order {
  const Order({
    this.id,
    required this.total,
    required this.createdAt,
    this.status = 'placed',
    this.items = const [],
  });

  final int? id;
  final double total;
  final DateTime createdAt;
  final String status;
  final List<OrderItem> items;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'total': total,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
    };
  }

  factory Order.fromMap(
    Map<String, dynamic> map, {
    List<OrderItem> items = const [],
  }) {
    return Order(
      id: map['id'] as int?,
      total: (map['total'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
      status: map['status'] as String? ?? 'placed',
      items: items,
    );
  }

  /// Builds a new order from current cart lines (not yet persisted).
  factory Order.fromCartItems(List<CartItem> cartItems) {
    final items = cartItems.map(OrderItem.fromCartItem).toList();
    final total = items.fold<double>(0, (sum, item) => sum + item.lineTotal);
    return Order(
      total: total,
      createdAt: DateTime.now(),
      status: 'placed',
      items: items,
    );
  }
}
