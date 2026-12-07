import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/database_helper.dart';

enum ProductSort {
  featured,
  priceLowHigh,
  priceHighLow,
  nameAZ,
}

/// Manages the product catalog, search, category, sort, and price filters.
/// Catalog is loaded from SQLite via [DatabaseHelper].
class ProductController extends ChangeNotifier {
  ProductController({
    List<Product>? seedProducts,
    DatabaseHelper? databaseHelper,
  })  : _db = databaseHelper ?? DatabaseHelper.instance,
        _seeded = seedProducts != null {
    if (seedProducts != null) {
      _products = List.unmodifiable(seedProducts);
      _applyCatalogBounds();
    }
  }

  static const String allCategory = 'All';

  final DatabaseHelper _db;
  final bool _seeded;

  List<Product> _products = const [];
  bool _isLoading = false;
  String? _loadError;

  double _catalogMinPrice = 0;
  double _catalogMaxPrice = 0;

  String _searchQuery = '';
  String _selectedCategory = allCategory;
  ProductSort _sort = ProductSort.featured;
  RangeValues _priceRange = const RangeValues(0, 0);

  bool get isLoading => _isLoading;
  String? get loadError => _loadError;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ProductSort get sort => _sort;
  RangeValues get priceRange => _priceRange;
  double get catalogMinPrice => _catalogMinPrice;
  double get catalogMaxPrice => _catalogMaxPrice;
  List<Product> get allProducts => List.unmodifiable(_products);

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != allCategory ||
      _sort != ProductSort.featured ||
      (_products.isNotEmpty &&
          (_priceRange.start > _catalogMinPrice + 0.01 ||
              _priceRange.end < _catalogMaxPrice - 0.01));

  List<String> get categories {
    final names = _products.map((p) => p.category).toSet().toList()..sort();
    return [allCategory, ...names];
  }

  /// Category counts for the welcome / filter UI (excludes "All").
  Map<String, int> get categoryCounts {
    final counts = <String, int>{};
    for (final product in _products) {
      counts[product.category] = (counts[product.category] ?? 0) + 1;
    }
    return counts;
  }

  List<Product> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = _products.where((product) {
      final matchesCategory = _selectedCategory == allCategory ||
          product.category == _selectedCategory;

      final matchesSearch = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);

      final matchesPrice = product.price >= _priceRange.start &&
          product.price <= _priceRange.end;

      return matchesCategory && matchesSearch && matchesPrice;
    }).toList();

    switch (_sort) {
      case ProductSort.featured:
        break;
      case ProductSort.priceLowHigh:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceHighLow:
        filtered.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.nameAZ:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }

    return filtered;
  }

  /// Opens SQLite (seeds on first run) and loads the product catalog.
  /// No-op when constructed with [seedProducts] (useful in widget tests).
  Future<void> loadProducts() async {
    if (_seeded) return;

    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      final products = await _db.getProducts();
      _products = List.unmodifiable(products);
      _applyCatalogBounds();
    } catch (error) {
      _loadError = error.toString();
      _products = const [];
      _catalogMinPrice = 0;
      _catalogMaxPrice = 0;
      _priceRange = const RangeValues(0, 0);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _applyCatalogBounds() {
    if (_products.isEmpty) {
      _catalogMinPrice = 0;
      _catalogMaxPrice = 0;
      _priceRange = const RangeValues(0, 0);
      return;
    }

    _catalogMinPrice =
        _products.map((p) => p.price).reduce((a, b) => a < b ? a : b);
    _catalogMaxPrice =
        _products.map((p) => p.price).reduce((a, b) => a > b ? a : b);
    _priceRange = RangeValues(_catalogMinPrice, _catalogMaxPrice);
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSort(ProductSort sort) {
    if (_sort == sort) return;
    _sort = sort;
    notifyListeners();
  }

  void setPriceRange(RangeValues range) {
    _priceRange = RangeValues(
      range.start.clamp(_catalogMinPrice, _catalogMaxPrice),
      range.end.clamp(_catalogMinPrice, _catalogMaxPrice),
    );
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = allCategory;
    _sort = ProductSort.featured;
    _priceRange = RangeValues(_catalogMinPrice, _catalogMaxPrice);
    notifyListeners();
  }
}
