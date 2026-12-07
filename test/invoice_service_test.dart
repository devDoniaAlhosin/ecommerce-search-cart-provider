import 'package:flutter_test/flutter_test.dart';
import 'package:w10_s19_ecommerce_search_cart_provider/models/order.dart';
import 'package:w10_s19_ecommerce_search_cart_provider/services/invoice_service.dart';

void main() {
  test('buildInvoicePdf returns non-empty PDF bytes for an order', () async {
    final order = Order(
      id: 5,
      total: 89.99,
      createdAt: DateTime(2026, 12, 7, 17, 57),
      status: 'placed',
      customerName: 'donia',
      phone: '01061642356',
      address: 'ssss',
      items: const [
        OrderItem(
          productId: '1',
          productName: 'Wireless Headphones',
          unitPrice: 89.99,
          quantity: 1,
        ),
      ],
    );

    final bytes = await InvoiceService.instance.buildInvoicePdf(order);

    expect(bytes, isNotEmpty);
    // PDF files start with "%PDF"
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
