import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:w10_s19_ecommerce_search_cart_provider/controllers/cart_controller.dart';
import 'package:w10_s19_ecommerce_search_cart_provider/controllers/product_controller.dart';
import 'package:w10_s19_ecommerce_search_cart_provider/models/product.dart';
import 'package:w10_s19_ecommerce_search_cart_provider/screens/welcome_screen.dart';

const _testProducts = [
  Product(
    id: '1',
    name: 'Wireless Headphones',
    description: 'Noise-cancelling over-ear headphones with 30h battery.',
    price: 89.99,
    category: 'Electronics',
    icon: Icons.headphones,
    color: Color(0xFF00897B),
  ),
  Product(
    id: '2',
    name: 'Smart Watch',
    description: 'Fitness tracking, heart rate, and notifications.',
    price: 149.99,
    category: 'Electronics',
    icon: Icons.watch,
    color: Color(0xFF00695C),
  ),
];

void main() {
  testWidgets('Welcome page opens the product catalog', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => ProductController(seedProducts: _testProducts),
          ),
          ChangeNotifierProvider(create: (_) => CartController()),
        ],
        child: MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
            useMaterial3: true,
          ),
          home: const WelcomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ShopEase'), findsWidgets);
    expect(find.text('Start shopping'), findsOneWidget);

    await tester.tap(find.text('Start shopping'));
    await tester.pumpAndSettle();

    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Sort & price'), findsOneWidget);
  });
}
