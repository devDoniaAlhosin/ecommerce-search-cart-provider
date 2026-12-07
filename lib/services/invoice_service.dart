import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/order.dart';

/// Builds invoice PDF bytes from an [Order].
///
/// Note: `pw.*` widgets are from the **pdf** package (document layout),
/// not Flutter UI widgets. They only describe how the PDF page is drawn.
class InvoiceService {
  InvoiceService._();

  static final InvoiceService instance = InvoiceService._();

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $h:$min';
  }

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  /// Creates invoice PDF bytes for [order] (returns [Uint8List]).
  Future<Uint8List> buildInvoicePdf(Order order) async {
    final doc = pw.Document();
    final orderId = order.id?.toString() ?? '—';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ShopEase',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.teal800,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Invoice',
                    style: pw.TextStyle(
                      fontSize: 16,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Invoice #$orderId',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text('Order #$orderId'),
                  pw.Text('Status: ${order.status}'),
                  pw.Text('Placed: ${_formatDate(order.createdAt)}'),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 28),
          pw.Text(
            'Bill to',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            order.customerName.isEmpty ? '—' : order.customerName,
          ),
          pw.Text(order.phone.isEmpty ? '—' : order.phone),
          pw.Text(order.address.isEmpty ? '—' : order.address),
          pw.SizedBox(height: 24),
          pw.TableHelper.fromTextArray(
            headers: const ['Item', 'Qty', 'Unit price', 'Line total'],
            data: [
              for (final item in order.items)
                [
                  item.productName,
                  '${item.quantity}',
                  _money(item.unitPrice),
                  _money(item.lineTotal),
                ],
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.teal800,
            ),
            cellAlignment: pw.Alignment.centerLeft,
            cellAlignments: {
              1: pw.Alignment.center,
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
            },
            border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
            headerCount: 1,
          ),
          pw.SizedBox(height: 16),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: pw.BoxDecoration(
                color: PdfColors.teal50,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                'Total: ${_money(order.total)}',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.teal900,
                ),
              ),
            ),
          ),
          pw.SizedBox(height: 36),
          pw.Divider(color: PdfColors.grey400),
          pw.SizedBox(height: 8),
          pw.Text(
            'Generated locally with ShopEase (sqflite + pdf).',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    return doc.save();
  }
}
