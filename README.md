# Week 18 / S35 — E-commerce with sqflite

ShopEase on this branch uses **sqflite** for local persistence: **Category**, **Product**, **CartItem**, and **Order** models, with a `DatabaseHelper` in `services/`. The product catalog is seeded into SQLite on first open. **Checkout** builds an `Order` from the cart and saves it.

For the Provider / search / animations assignment (in-memory mock catalog), see branch `master`.

## Branches

| Branch | Contents |
|--------|----------|
| `master` | Week 10 / S19: Provider, search/filters, cart, animations, **mock** catalog |
| `s35-w18-ecommerce-sqflite` (**current**) | Same UI + models + `services/database_helper.dart` (sqflite, orders) |

```bash
git checkout master
git checkout s35-w18-ecommerce-sqflite
```

## Features (this session)

- SQLite database via `sqflite` + `path`
- Models with `toMap` / `fromMap`: Category, Product, CartItem, Order / OrderItem
- `DatabaseHelper` singleton: create tables, seed catalog, CRUD
- Catalog loaded from DB into `ProductController`
- Checkout → generate `Order` from cart → persist `orders` + `order_items` → clear cart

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
    category.dart                   # id, name
    product.dart                    # catalog row (icon/color as ints in DB)
    cart_item.dart                  # product + quantity
    order.dart                      # Order + OrderItem + fromCartItems()
  services/
    database_helper.dart            # sqflite: open, seed, CRUD
  controllers/
    product_controller.dart         # Load catalog from DB; search/filters
    cart_controller.dart            # Cart UI + placeOrder()
  screens/
    welcome_screen.dart
    product_list_screen.dart
    cart_screen.dart                # Checkout places an Order
  widgets/
    product_card.dart
    category_filter_bar.dart
    filter_panel.dart
    product_detail_sheet.dart
    cart_icon_button.dart
    empty_state.dart
```

There is **no** `mock_products.dart` on this branch — seed data lives inside `DatabaseHelper`.

## Models

| Model | Main fields | SQLite table |
|-------|-------------|--------------|
| `Category` | `id`, `name` | `categories` |
| `Product` | `id`, `name`, `description`, `price`, `category`, `icon`, `color` | `products` (`iconCode`, `colorValue`) |
| `CartItem` | `product`, `quantity` | `cart_items` (`productId`, `quantity`) |
| `Order` | `id`, `total`, `createdAt`, `status`, `items` | `orders` |
| `OrderItem` | `productId`, `productName`, `unitPrice`, `quantity` | `order_items` |

- All models use `toMap` / `fromMap`.
- `Order.fromCartItems(cart)` snapshots cart lines at checkout.
- `OrderItem.fromCartItem(cartItem)` copies product id, name, price, and quantity.

## DatabaseHelper (`lib/services/database_helper.dart`)

Singleton that owns `ecommerce.db` (version 2).

**Tables:** `categories`, `products`, `cart_items`, `orders`, `order_items`

**Useful APIs:**

| Method | Role |
|--------|------|
| `getCategories` / `insertCategory` | Category CRUD |
| `getProducts` / `insertProduct` | Product CRUD |
| `getCartItems` / `upsertCartItem` / `clearCart` | Cart table CRUD |
| `createOrderFromCart` / `insertOrder` | Generate and save an order |
| `getOrders` / `getOrderById` / `getOrderItems` | Read placed orders |

On first create, categories (Electronics, Clothing, Home, Sports) and 12 products are seeded. Upgrading from v1 adds the order tables via `onUpgrade`.

## App flow

```
Start
  → ProductController.loadProducts()
  → DatabaseHelper opens ecommerce.db
  → seed (first run) → getProducts() → UI filters

Shop → add to cart (Provider)

Checkout
  → CartController.placeOrder()
  → Order.fromCartItems(cart)
  → DatabaseHelper.insertOrder (orders + order_items)
  → clear cart
  → SnackBar shows Order #id
```

## Dependencies

| Package | Use |
|---------|-----|
| `provider` | UI state (`ProductController`, `CartController`) |
| `sqflite` | Local SQLite |
| `path` | Database file path |

## Out of scope

Online payment, authentication, REST APIs, and network product images. Orders are stored locally only (no server sync).
