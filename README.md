# Week 19 / S38 — E-commerce Invoice PDF

ShopEase on this branch adds **PDF invoice export** for placed orders. It builds on the sqflite checkout/orders flow from `s35-w18-ecommerce-sqflite`, with:

- `InvoiceService` — builds PDF bytes (`Uint8List`) using the `pdf` package  
- `InvoiceController` — Provider API to generate / preview / export an invoice for an `Order`

## Branches

| Branch | Contents |
|--------|----------|
| `master` | Week 10 / S19: Provider, search/filters, cart, animations, mock catalog |
| `s35-w18-ecommerce-sqflite` | Models + `DatabaseHelper` (sqflite), checkout, orders |
| `s38-w19-ecommerce-invoice` (**current**) | Invoice PDF via `InvoiceController` + `InvoiceService` |

```bash
git checkout master
git checkout s35-w18-ecommerce-sqflite
git checkout s38-w19-ecommerce-invoice
```

## Features (this session)

- Generate an invoice PDF from an `Order` (customer, lines, total)
- `InvoiceController` keeps the PDF `Uint8List` and exposes preview/export
- Preview invoice (`Printing.layoutPdf`)
- Export / share invoice (`share_plus` + temp PDF under `Directory.systemTemp`)
- Invoice actions on **Order details** only (success screen links there)

## Run

```bash
flutter pub get
flutter run
```

## Project structure (invoice focus)

```
lib/
  models/
    order.dart                      # Order + OrderItem (from s35)
  controllers/
    order_controller.dart           # Load orders from SQLite
    invoice_controller.dart         # Export invoice for an Order (holds Uint8List)
  services/
    database_helper.dart            # sqflite (orders)
    invoice_service.dart            # PDF layout only → Uint8List
  screens/
    order_detail_screen.dart        # Preview + Export invoice
    order_success_screen.dart       # "Open order" → details (invoice there)
    ...
```

## Why service vs controller?

- **`InvoiceService`**: builds the PDF document. It uses `pw.*` from the **pdf** package — those are **PDF page widgets**, not Flutter UI widgets.
- **`InvoiceController`**: Provider layer tied to an **Order**. It calls the service, keeps the `Uint8List` bytes, and exposes **preview / export** for the UI.

## Invoice flow

```
Order (from SQLite)
  → InvoiceController.generateInvoice(order)
  → InvoiceService.buildInvoicePdf(order)
  → Uint8List (stored on controller)
  → previewInvoice / exportInvoice
```

Invoice actions are **only on the Order details screen** (opened from My Orders or after checkout via “Open order”).

**My Orders** → tap an order → **Preview invoice** / **Export invoice**.

## APIs

| Layer | Method | Role |
|-------|--------|------|
| Service | `buildInvoicePdf(Order)` | Returns `Uint8List` |
| Controller | `generateInvoice(Order)` | Build + keep bytes |
| Controller | `previewInvoice(Order)` | Print/preview dialog |
| Controller | `exportInvoice(Order)` | Share/save PDF file |

## Dependencies

| Package | Use |
|---------|-----|
| `sqflite` / `path` | Local orders DB (from s35) |
| `provider` | UI state |
| `pdf` | Build PDF document |
| `printing` | Preview PDF (print dialog) |
| `share_plus` | Export/share invoice PDF file |

## Out of scope

Email delivery, payment gateways, and server-side PDF generation. Invoices are created on-device from local order data.
