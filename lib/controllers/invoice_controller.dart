import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../models/order.dart';
import '../services/invoice_service.dart';

/// Provider-facing API for exporting an [Order] invoice as PDF.
///
/// Holds the last generated [Uint8List] bytes and drives preview/export.
/// Export writes to [Directory.systemTemp] (no path_provider/JNI) then shares
/// via [SharePlus]. Preview uses [Printing] when the plugin is linked.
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

  String _fileName(Order order) => 'invoice_order_${order.id ?? 'draft'}.pdf';

  /// Builds PDF bytes for [order] and keeps them for preview/export.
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

  Future<File> _writeTempPdf(Order order, Uint8List bytes) async {
    final file = File('${Directory.systemTemp.path}/${_fileName(order)}');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Generate then open print/preview; falls back to share if plugin missing.
  Future<void> previewInvoice(Order order) async {
    final bytes = await generateInvoice(order);
    try {
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: _fileName(order).replaceAll('.pdf', ''),
      );
    } on MissingPluginException {
      await _shareFile(order, bytes);
    }
  }

  /// Generate, write temp PDF, then open the system share sheet.
  Future<void> exportInvoice(Order order) async {
    final bytes = await generateInvoice(order);
    await _shareFile(order, bytes);
  }

  Future<void> _shareFile(Order order, Uint8List bytes) async {
    final file = await _writeTempPdf(order, bytes);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf', name: _fileName(order))],
      subject: 'ShopEase invoice #${order.id ?? ''}',
      text: 'Invoice for order #${order.id ?? ''}',
    );
  }

  void clear() {
    _order = null;
    _pdfBytes = null;
    _error = null;
    _isBusy = false;
    notifyListeners();
  }
}
