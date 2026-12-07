import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/cart_item.dart';
import '../models/category.dart';
import '../models/order.dart';
import '../models/product.dart';

/// Singleton helper for the ShopEase SQLite database.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'ecommerce.db';
  static const int _dbVersion = 3;

  static const String tableCategories = 'categories';
  static const String tableProducts = 'products';
  static const String tableCartItems = 'cart_items';
  static const String tableOrders = 'orders';
  static const String tableOrderItems = 'order_items';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableCategories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableProducts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        category TEXT NOT NULL,
        iconCode INTEGER NOT NULL,
        colorValue INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableCartItems (
        productId TEXT PRIMARY KEY,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (productId) REFERENCES $tableProducts (id)
      )
    ''');

    await _createOrderTables(db);
    await _seed(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createOrderTables(db);
    }
    if (oldVersion < 3) {
      await _addOrderCustomerColumns(db);
    }
  }

  Future<void> _createOrderTables(Database db) async {
    await db.execute('''
      CREATE TABLE $tableOrders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        total REAL NOT NULL,
        createdAt TEXT NOT NULL,
        status TEXT NOT NULL,
        customerName TEXT NOT NULL DEFAULT '',
        phone TEXT NOT NULL DEFAULT '',
        address TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableOrderItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orderId INTEGER NOT NULL,
        productId TEXT NOT NULL,
        productName TEXT NOT NULL,
        unitPrice REAL NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (orderId) REFERENCES $tableOrders (id)
      )
    ''');
  }

  Future<void> _addOrderCustomerColumns(Database db) async {
    await db.execute(
      "ALTER TABLE $tableOrders ADD COLUMN customerName TEXT NOT NULL DEFAULT ''",
    );
    await db.execute(
      "ALTER TABLE $tableOrders ADD COLUMN phone TEXT NOT NULL DEFAULT ''",
    );
    await db.execute(
      "ALTER TABLE $tableOrders ADD COLUMN address TEXT NOT NULL DEFAULT ''",
    );
  }

  /// Seeds categories and products on first database create.
  Future<void> _seed(Database db) async {
    const categoryNames = ['Electronics', 'Clothing', 'Home', 'Sports'];
    for (final name in categoryNames) {
      await db.insert(
        tableCategories,
        Category(name: name).toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    for (final product in _seedProducts) {
      await db.insert(
        tableProducts,
        product.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // --- Categories ---

  Future<List<Category>> getCategories() async {
    final db = await database;
    final maps = await db.query(tableCategories, orderBy: 'name ASC');
    return maps.map(Category.fromMap).toList();
  }

  Future<int> insertCategory(Category category) async {
    final db = await database;
    return db.insert(
      tableCategories,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Products ---

  Future<List<Product>> getProducts() async {
    final db = await database;
    final maps = await db.query(tableProducts);
    return maps.map(Product.fromMap).toList();
  }

  Future<int> insertProduct(Product product) async {
    final db = await database;
    return db.insert(
      tableProducts,
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Product?> getProductById(String id) async {
    final db = await database;
    final maps = await db.query(
      tableProducts,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  // --- Cart ---

  Future<List<CartItem>> getCartItems() async {
    final db = await database;
    final maps = await db.query(tableCartItems);
    final items = <CartItem>[];

    for (final map in maps) {
      final productId = map['productId'] as String;
      final product = await getProductById(productId);
      if (product == null) continue;
      items.add(CartItem.fromMap(map, product));
    }

    return items;
  }

  Future<int> upsertCartItem(CartItem item) async {
    final db = await database;
    return db.insert(
      tableCartItems,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteCartItem(String productId) async {
    final db = await database;
    return db.delete(
      tableCartItems,
      where: 'productId = ?',
      whereArgs: [productId],
    );
  }

  Future<int> clearCart() async {
    final db = await database;
    return db.delete(tableCartItems);
  }

  // --- Orders ---

  /// Persists a new [Order] (and its line items) and returns the row id.
  Future<Order> insertOrder(Order order) async {
    final db = await database;

    final orderId = await db.insert(tableOrders, order.toMap());
    final savedItems = <OrderItem>[];

    for (final item in order.items) {
      final row = OrderItem(
        orderId: orderId,
        productId: item.productId,
        productName: item.productName,
        unitPrice: item.unitPrice,
        quantity: item.quantity,
      );
      final itemId = await db.insert(tableOrderItems, row.toMap());
      savedItems.add(
        OrderItem(
          id: itemId,
          orderId: orderId,
          productId: item.productId,
          productName: item.productName,
          unitPrice: item.unitPrice,
          quantity: item.quantity,
        ),
      );
    }

    return Order(
      id: orderId,
      total: order.total,
      createdAt: order.createdAt,
      status: order.status,
      customerName: order.customerName,
      phone: order.phone,
      address: order.address,
      items: savedItems,
    );
  }

  /// Builds an [Order] from cart lines and saves it to SQLite.
  Future<Order> createOrderFromCart(
    List<CartItem> cartItems, {
    String customerName = '',
    String phone = '',
    String address = '',
  }) async {
    if (cartItems.isEmpty) {
      throw StateError('Cannot create an order from an empty cart.');
    }
    final order = Order.fromCartItems(
      cartItems,
      customerName: customerName,
      phone: phone,
      address: address,
    );
    return insertOrder(order);
  }

  Future<List<Order>> getOrders() async {
    final db = await database;
    final maps = await db.query(
      tableOrders,
      orderBy: 'createdAt DESC',
    );

    final orders = <Order>[];
    for (final map in maps) {
      final id = map['id'] as int;
      final items = await getOrderItems(id);
      orders.add(Order.fromMap(map, items: items));
    }
    return orders;
  }

  Future<Order?> getOrderById(int id) async {
    final db = await database;
    final maps = await db.query(
      tableOrders,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final items = await getOrderItems(id);
    return Order.fromMap(maps.first, items: items);
  }

  Future<List<OrderItem>> getOrderItems(int orderId) async {
    final db = await database;
    final maps = await db.query(
      tableOrderItems,
      where: 'orderId = ?',
      whereArgs: [orderId],
    );
    return maps.map(OrderItem.fromMap).toList();
  }
}

/// Initial catalog written into SQLite on first open.
const List<Product> _seedProducts = [
  Product(
    id: '1',
    name: 'Wireless Headphones',
    description: 'Noise-cancelling over-ear headphones with 30h battery.',
    price: 89.99,
    category: 'Electronics',
    icon: Icons.headphones,
    color: Color(0xFF00897B),
  ),
  Product(
    id: '2',
    name: 'Smart Watch',
    description: 'Fitness tracking, heart rate, and notifications.',
    price: 149.99,
    category: 'Electronics',
    icon: Icons.watch,
    color: Color(0xFF00695C),
  ),
  Product(
    id: '3',
    name: 'Bluetooth Speaker',
    description: 'Portable waterproof speaker with deep bass.',
    price: 59.99,
    category: 'Electronics',
    icon: Icons.speaker,
    color: Color(0xFF26A69A),
  ),
  Product(
    id: '4',
    name: 'Cotton T-Shirt',
    description: 'Soft everyday tee in classic fit.',
    price: 24.99,
    category: 'Clothing',
    icon: Icons.checkroom,
    color: Color(0xFF5C6BC0),
  ),
  Product(
    id: '5',
    name: 'Denim Jacket',
    description: 'Lightweight jacket for cool evenings.',
    price: 79.99,
    category: 'Clothing',
    icon: Icons.dry_cleaning,
    color: Color(0xFF3949AB),
  ),
  Product(
    id: '6',
    name: 'Running Shoes',
    description: 'Cushioned sneakers for daily runs.',
    price: 99.99,
    category: 'Clothing',
    icon: Icons.directions_run,
    color: Color(0xFF7986CB),
  ),
  Product(
    id: '7',
    name: 'Coffee Maker',
    description: 'Brew a fresh pot in under 10 minutes.',
    price: 69.99,
    category: 'Home',
    icon: Icons.coffee,
    color: Color(0xFF8D6E63),
  ),
  Product(
    id: '8',
    name: 'Desk Lamp',
    description: 'Adjustable LED lamp with warm and cool modes.',
    price: 34.99,
    category: 'Home',
    icon: Icons.lightbulb,
    color: Color(0xFFA1887F),
  ),
  Product(
    id: '9',
    name: 'Throw Pillow',
    description: 'Soft accent pillow for sofa or bed.',
    price: 19.99,
    category: 'Home',
    icon: Icons.weekend,
    color: Color(0xFF6D4C41),
  ),
  Product(
    id: '10',
    name: 'Yoga Mat',
    description: 'Non-slip mat for home workouts.',
    price: 29.99,
    category: 'Sports',
    icon: Icons.self_improvement,
    color: Color(0xFF43A047),
  ),
  Product(
    id: '11',
    name: 'Water Bottle',
    description: 'Insulated stainless steel, 750ml.',
    price: 22.99,
    category: 'Sports',
    icon: Icons.sports_bar,
    color: Color(0xFF66BB6A),
  ),
  Product(
    id: '12',
    name: 'Resistance Bands',
    description: 'Set of 5 bands for strength training.',
    price: 18.99,
    category: 'Sports',
    icon: Icons.fitness_center,
    color: Color(0xFF2E7D32),
  ),
];
