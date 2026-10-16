import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:w10_s19_ecommerce_search_cart_provider/main.dart';

void main() {
  testWidgets('Welcome page opens the product catalog', (tester) async {
    await tester.pumpWidget(const ShopEaseApp());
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
