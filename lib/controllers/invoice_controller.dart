import 'package:flutter/foundation.dart';
import 'package:printing/printing.dart';

import '../models/order.dart';
import '../services/invoice_service.dart';

/// Provider-facing API for exporting an [Order] invoice as PDF.
///
/// Holds the last generated [Uint8List] bytes and drives preview/share.
class InvoiceController extends ChangeNotifier {
  InvoiceController({InvoiceService? invoiceService})
      : _invoiceService = invoiceService ?? InvoiceService.instance;

  final InvoiceService _invoiceService;

  Order? _order;
  Uint8List? _pdfBytes;
  bool _isBusy = false;
  String? _error;

  Order? get order => _order;
  Uint8List? get pdfBytes => _pdfBytes;
  bool get isBusy => _isBusy;
  String? get error => _error;
  bool get hasPdf => _pdfBytes != null;

  /// Builds PDF bytes for [order] and keeps them for preview/share/export.
  Future<Uint8List> generateInvoice(Order order) async {
    _isBusy = true;
    _error = null;
    _order = order;
    notifyListeners();

    try {
      final bytes = await _invoiceService.buildInvoicePdf(order);
      _pdfBytes = bytes;
      return bytes;
    } catch (e) {
      _error = e.toString();
      _pdfBytes = null;
      rethrow;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  /// Generate (if needed) then open the system print/preview dialog.
  Future<void> previewInvoice(Order order) async {
    final bytes = await generateInvoice(order);
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: 'invoice_order_${order.id ?? 'draft'}',
    );
  }

  /// Generate (if needed) then share/save the PDF file.
  Future<void> shareInvoice(Order order) async {
    final bytes = await generateInvoice(order);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'invoice_order_${order.id ?? 'draft'}.pdf',
    );
  }

  /// Export = share/save, tied to the given [order].
  Future<void> exportInvoice(Order order) => shareInvoice(order);

  void clear() {
    _order = null;
    _pdfBytes = null;
    _error = null;
    _isBusy = false;
    notifyListeners();
  }
}
