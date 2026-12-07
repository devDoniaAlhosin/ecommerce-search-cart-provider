import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/order.dart';

/// Builds invoice PDF bytes from an [Order].
///
/// Note: `pw.*` widgets are from the **pdf** package (document layout),
/// not Flutter UI widgets. They only describe how the PDF page is drawn.
///
/// Uses Helvetica (default) — keep text ASCII-safe to avoid font encoding errors.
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

  String _money(double value) => 'USD ${value.toStringAsFixed(2)}';

  String _safe(String value) {
    if (value.trim().isEmpty) return '-';
    // Helvetica cannot encode many Unicode glyphs (e.g. em dash).
    return value
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('×', 'x')
        .replaceAll('•', '-');
  }

  /// Creates invoice PDF bytes for [order] (returns [Uint8List]).
  Future<Uint8List> buildInvoicePdf(Order order) async {
    final doc = pw.Document();
    final orderId = order.id?.toString() ?? '-';

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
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
                        style: const pw.TextStyle(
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
                      pw.Text('Status: ${_safe(order.status)}'),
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
              pw.Text(_safe(order.customerName)),
              pw.Text(_safe(order.phone)),
              pw.Text(_safe(order.address)),
              pw.SizedBox(height: 24),
              _itemsTable(order),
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
              pw.Spacer(),
              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 8),
              pw.Text(
                'Generated locally with ShopEase (sqflite + pdf).',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey600,
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  pw.Widget _itemsTable(Order order) {
    final headerStyle = pw.TextStyle(
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    );
    final headerDecoration = const pw.BoxDecoration(color: PdfColors.teal800);

    pw.TableRow header() => pw.TableRow(
          decoration: headerDecoration,
          children: [
            _cell('Item', style: headerStyle),
            _cell('Qty', style: headerStyle, align: pw.TextAlign.center),
            _cell('Unit', style: headerStyle, align: pw.TextAlign.right),
            _cell('Line total', style: headerStyle, align: pw.TextAlign.right),
          ],
        );

    final rows = <pw.TableRow>[
      header(),
      for (final item in order.items)
        pw.TableRow(
          children: [
            _cell(_safe(item.productName)),
            _cell('${item.quantity}', align: pw.TextAlign.center),
            _cell(_money(item.unitPrice), align: pw.TextAlign.right),
            _cell(_money(item.lineTotal), align: pw.TextAlign.right),
          ],
        ),
    ];

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1.5),
        3: const pw.FlexColumnWidth(1.5),
      },
      children: rows,
    );
  }

  pw.Widget _cell(
    String text, {
    pw.TextStyle? style,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text, style: style, textAlign: align),
    );
  }
}
