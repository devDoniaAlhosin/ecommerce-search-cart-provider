# Week 18 / S35 — E-commerce with sqflite

ShopEase on this branch uses **sqflite** for local persistence: **Category**, **Product**, **CartItem**, and **Order** models, with a `DatabaseHelper` in `services/`. The product catalog is seeded into SQLite on first open. **Checkout** collects delivery details, builds an `Order` from the cart, and saves it.

For the Provider / search / animations assignment (in-memory mock catalog), see branch `master`.

## Branches

| Branch | Contents |
|--------|----------|
| `master` | Week 10 / S19: Provider, search/filters, cart, animations, **mock** catalog |
| `s35-w18-ecommerce-sqflite` (**current**) | Same UI + models + `services/database_helper.dart` (sqflite, checkout/orders) |

```bash
git checkout master
git checkout s35-w18-ecommerce-sqflite
```

## Features (this session)

- SQLite database via `sqflite` + `path`
- Models with `toMap` / `fromMap`: Category, Product, CartItem, Order / OrderItem
- `DatabaseHelper` singleton: create tables, seed catalog, CRUD
- Catalog loaded from DB into `ProductController`
- Full checkout flow: Cart → Checkout form → Place order → Success screen
- Orders list + order details loaded from SQLite

## Screenshots

| Order placed | My Orders | Order details |
|:---:|:---:|:---:|
| ![Order placed](screenshots/order-placed.png) | ![My Orders](screenshots/orders.png) | ![Order details](screenshots/order-details.png) |

**Order placed** — confirmation after checkout saves the order with sqflite  
**My Orders** — list of orders from the local database  
**Order details** — status, delivery info, line items, and total  

## Run

```bash
flutter pub get
flutter run
```

## Project structure

```
lib/
  main.dart                         # MultiProvider + ProductController.loadProducts()
  models/
    category.dart
    product.dart
    cart_item.dart
    order.dart                      # Order + OrderItem + fromCartItems()
  services/
    database_helper.dart            # sqflite: open, seed, CRUD
  controllers/
    product_controller.dart         # Load catalog from DB; search/filters
    cart_controller.dart            # Cart UI + placeOrder()
    order_controller.dart           # Load orders from SQLite
  screens/
    welcome_screen.dart
    product_list_screen.dart        # Orders icon in app bar
    cart_screen.dart                # Opens Checkout / Orders
    checkout_screen.dart            # Summary + delivery form → place order
    order_success_screen.dart       # Confirmation + links to order/orders
    orders_screen.dart              # List of placed orders
    order_detail_screen.dart        # Single order details
  widgets/
    ...
```


There is **no** `mock_products.dart` on this branch — seed data lives inside `DatabaseHelper`.

## Models

| Model | Main fields | SQLite table |
|-------|-------------|--------------|
| `Category` | `id`, `name` | `categories` |
| `Product` | `id`, `name`, `description`, `price`, `category`, `icon`, `color` | `products` |
| `CartItem` | `product`, `quantity` | `cart_items` |
| `Order` | `id`, `total`, `createdAt`, `status`, `customerName`, `phone`, `address`, `items` | `orders` |
| `OrderItem` | `productId`, `productName`, `unitPrice`, `quantity` | `order_items` |

## Checkout & orders flow

```
Cart
  → Checkout (review lines + name / phone / address)
  → Place order
  → CartController.placeOrder(...)
  → Order.fromCartItems + DatabaseHelper.insertOrder
  → clear cart
  → Order success

Shop / Cart app bar (receipt icon)
  → Orders list (OrderController.loadOrders)
  → tap order → Order details (getOrderById)
```

## DatabaseHelper (`lib/services/database_helper.dart`)

Singleton that owns `ecommerce.db` (version 3).

**Tables:** `categories`, `products`, `cart_items`, `orders`, `order_items`

| Method | Role |
|--------|------|
| `getProducts` / `insertProduct` | Product CRUD |
| `createOrderFromCart` / `insertOrder` | Generate and save an order |
| `getOrders` / `getOrderById` | Read placed orders |

On first create, categories and 12 products are seeded. Upgrades add order tables (v2) and customer columns (v3).

## Dependencies

| Package | Use |
|---------|-----|
| `provider` | UI state |
| `sqflite` | Local SQLite |
| `path` | Database file path |

## Out of scope

Online payment, authentication, REST APIs, and network product images. Orders are stored locally only.
