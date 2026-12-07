import 'product.dart';

class CartItem {
  CartItem({
    required this.product,
    this.quantity = 1,
  });

  final Product product;
  int quantity;

  double get lineTotal => product.price * quantity;

  /// Row shape for the `cart_items` table (product resolved separately).
  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(
    Map<String, dynamic> map,
    Product product,
  ) {
    return CartItem(
      product: product,
      quantity: map['quantity'] as int,
    );
  }
}
