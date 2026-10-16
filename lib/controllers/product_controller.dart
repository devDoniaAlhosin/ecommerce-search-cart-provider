import 'package:flutter/material.dart';

import '../data/mock_products.dart';
import '../models/product.dart';

enum ProductSort {
  featured,
  priceLowHigh,
  priceHighLow,
  nameAZ,
}

/// Manages the product catalog, search, category, sort, and price filters.
class ProductController extends ChangeNotifier {
  ProductController({List<Product>? products})
      : _products = List.unmodifiable(products ?? mockProducts) {
    _catalogMinPrice = _products
        .map((p) => p.price)
        .reduce((a, b) => a < b ? a : b);
    _catalogMaxPrice = _products
        .map((p) => p.price)
        .reduce((a, b) => a > b ? a : b);
    _priceRange = RangeValues(_catalogMinPrice, _catalogMaxPrice);
  }

  static const String allCategory = 'All';

  final List<Product> _products;
  late final double _catalogMinPrice;
  late final double _catalogMaxPrice;

  String _searchQuery = '';
  String _selectedCategory = allCategory;
  ProductSort _sort = ProductSort.featured;
  late RangeValues _priceRange;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ProductSort get sort => _sort;
  RangeValues get priceRange => _priceRange;
  double get catalogMinPrice => _catalogMinPrice;
  double get catalogMaxPrice => _catalogMaxPrice;
  List<Product> get allProducts => _products;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != allCategory ||
      _sort != ProductSort.featured ||
      _priceRange.start > _catalogMinPrice + 0.01 ||
      _priceRange.end < _catalogMaxPrice - 0.01;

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
