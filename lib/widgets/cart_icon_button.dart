import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/cart_controller.dart';
import '../screens/cart_screen.dart';

class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartController>(
      builder: (context, cart, _) {
        final count = cart.itemCount;

        return IconButton(
          tooltip: 'Cart',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CartScreen(),
              ),
            );
          },
          // AnimatedScale: cart icon "pops" when the badge count changes.
          icon: AnimatedScale(
            scale: count > 0 ? 1.0 : 0.92,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            child: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: Icon(
                count > 0
                    ? Icons.shopping_cart
                    : Icons.shopping_cart_outlined,
              ),
            ),
          ),
        );
      },
    );
  }
}
