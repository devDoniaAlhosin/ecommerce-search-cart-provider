# Week 10 / S19 — E-commerce Search & Cart (Provider)

**ShopEase** is a beginner-friendly Flutter e-commerce demo for **Week 10, Session 19**. It shows how to manage shared UI state with the **Provider** package, filter products by search / category / sort / price, and keep cart quantity logic outside of widgets.

## Branches

| Branch | Contents |
|--------|----------|
| `master` (**current**) | Week 10 / S19: Provider, search/filters, cart, animations, mock catalog |
| `s35-w18-ecommerce-sqflite` | Week 18 / S35: Category / Product / Cart / Order + sqflite checkout |
| `s38-w19-ecommerce-invoice` | Week 19 / S38: Invoice PDF export (`InvoiceController` + `InvoiceService`) |

```bash
git checkout master
git checkout s35-w18-ecommerce-sqflite
git checkout s38-w19-ecommerce-invoice
```

## Features

- **Welcome page** with brand intro, feature chips, and category shortcuts
- Product listing with a responsive grid (2 / 3 / 4 columns by screen width)
- Live search by name, description, or category
- Category filter chips (`All`, Electronics, Clothing, Home, Sports)
- **Sort** (Featured, Price ↑, Price ↓, Name A–Z) and **price range** slider
- Product detail bottom sheet (tap a card)
- Shopping cart with add / remove / increment / decrement and live total
- Smooth UI polish with **`AnimatedScale`** and **`AnimatedContainer`**
- Offline mock catalog (Material icons — no network images required)

## Screenshots

| Welcome | Shop | Cart |
|:---:|:---:|:---:|
| ![Welcome screen](screenshots/welcome.png) | ![Shop / product list](screenshots/shop.png) | ![Shopping cart](screenshots/cart.png) |

**Welcome** — brand intro, feature chips, and category shortcuts  
**Shop** — search, category chips, sort & price filters, product grid  
**Cart** — quantity controls, line total, and checkout bar  

## Run the app

```bash
flutter pub get
flutter run
```

## Project structure

```
lib/
  main.dart                      # MultiProvider + MaterialApp theme
  models/
    product.dart
    cart_item.dart
  data/
    mock_products.dart           # Sample catalog
  controllers/
    product_controller.dart      # Search, category, sort, price filters
    cart_controller.dart         # Cart quantities and totals
  screens/
    welcome_screen.dart          # Entry / Welcome page
    product_list_screen.dart
    cart_screen.dart
  widgets/
    product_card.dart            # AnimatedScale press feedback
    category_filter_bar.dart     # AnimatedContainer chip transitions
    filter_panel.dart            # Sort chips + price RangeSlider
    product_detail_sheet.dart
    cart_icon_button.dart
    empty_state.dart
```

## App flow

1. **Welcome** → Start shopping or tap a category shortcut  
2. **Shop** → search, category chips, sort & price filters  
3. **Product detail** → tap a card to review and add to cart  
4. **Cart** → adjust quantities and see the live total  

## Provider & controllers

| Controller | Responsibility |
|---|---|
| `ProductController` | Catalog, `searchQuery`, `selectedCategory`, `sort`, `priceRange`, `filteredProducts`, `resetFilters()` |
| `CartController` | Cart lines, `itemCount`, `totalPrice`, quantity helpers |

Both extend `ChangeNotifier`. Screens use `context.watch` / `Consumer` so the UI rebuilds when state changes — without passing callbacks through every widget.

### Filtering pipeline

```
catalog
  → match search (name / description / category)
  → match selected category
  → match price range
  → sort (featured / price / name)
  → filteredProducts
```

---

## Assignment focus: `AnimatedScale` & `AnimatedContainer`

Both widgets are **implicit animations**: you change a property and rebuild; Flutter interpolates the old value to the new value using `duration` and `curve`. You do **not** create an `AnimationController` yourself.

Official docs:

- [AnimatedScale](https://api.flutter.dev/flutter/widgets/AnimatedScale-class.html)
- [AnimatedContainer](https://api.flutter.dev/flutter/widgets/AnimatedContainer-class.html)
- [Cookbook: Animate a container](https://docs.flutter.dev/cookbook/animation/animated-container)
- [Implicitly animated widgets](https://api.flutter.dev/flutter/widgets/ImplicitlyAnimatedWidget-class.html)

### What is `AnimatedScale`?

`AnimatedScale` is the animated version of `Transform.scale`. When the `scale` value changes (for example from `1.0` to `0.95`), the child smoothly shrinks or grows over the given duration.

**Typical use:** press feedback, attention “pop”, selected emphasis.

### What is `AnimatedContainer`?

`AnimatedContainer` is the animated version of `Container`. When properties such as `padding`, `color`, `decoration`, `width`, or `boxShadow` change, it animates between the old and new values.

**Typical use:** selected / unselected styles, growing pills, soft layout polish.

### How we applied them in ShopEase

#### 1. Welcome page (`lib/screens/welcome_screen.dart`)

| Widget | What changes | Why |
|---|---|---|
| `AnimatedScale` | Logo / title entrance from `0.85` → `1.0` | Friendly first impression |
| `AnimatedContainer` | Logo size and shadow on load | Soft brand reveal |
| `AnimatedScale` + `AnimatedContainer` | Category shortcut press | Interactive shortcuts into the shop |

#### 2. Product cards — press feel (`lib/widgets/product_card.dart`)

| Widget | What changes | Why |
|---|---|---|
| `AnimatedScale` (card) | `scale`: `1.0` → `0.95` while pressed | Card feels clickable |
| `AnimatedScale` (icon) | Icon scales up slightly on press | Extra “alive” feedback |
| `AnimatedContainer` | Shadow blur / offset while pressed | Elevation eases in and out |

#### 3. Category & sort chips (`category_filter_bar.dart`, `filter_panel.dart`)

| Widget | What changes | Why |
|---|---|---|
| `AnimatedScale` | Selected chip slightly larger | Highlights the active choice |
| `AnimatedContainer` | Color, padding, border, shadow | Smooth selected ↔ unselected transition |

#### 4. Cart quantity pill & total bar (`lib/screens/cart_screen.dart`)

| Widget | What changes | Why |
|---|---|---|
| `AnimatedContainer` (qty pill) | Padding and background when `quantity > 1` | Shows that the line has more than one item |
| `AnimatedContainer` (bottom bar) | Slight padding change with cart size | Soft motion when totals update |

### Quick mental model

```
User action  →  controller / setState updates a value
             →  widget rebuilds with new scale / color / padding
             →  AnimatedScale / AnimatedContainer tween to the new look
```

---

## Learning goals covered

1. Separate UI from state with Provider + `ChangeNotifier` controllers  
2. Filter a list with search, category, sort, and price range  
3. Manage cart quantity and derived totals  
4. Build a welcome → shop → detail → cart flow  
5. Apply implicit animations (`AnimatedScale`, `AnimatedContainer`) for a smoother UX  

## Out of scope (master)

On **master**, persistence, real checkout/payment, authentication, REST APIs, and image assets are kept out so the assignment stays focused on Provider and animations.

- Local SQLite + orders: branch `s35-w18-ecommerce-sqflite`
- Invoice PDF preview/export (`Uint8List` via `InvoiceController`): branch `s38-w19-ecommerce-invoice`
