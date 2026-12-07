import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/product_controller.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_panel.dart';
import '../widgets/product_card.dart';
import 'orders_screen.dart';
import 'welcome_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  bool _showFilters = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final query = context.read<ProductController>().searchQuery;
    if (_searchController.text != query) {
      _searchController.text = query;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _crossAxisCount(double width) {
    if (width >= 1100) return 4;
    if (width >= 700) return 3;
    return 2;
  }

  void _resetAll(ProductController controller) {
    _searchController.clear();
    controller.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final productController = context.watch<ProductController>();
    final products = productController.filteredProducts;
    final theme = Theme.of(context);
    final hasQuery = productController.searchQuery.isNotEmpty;
    final category = productController.selectedCategory;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Welcome',
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const WelcomeScreen()),
            );
          },
          icon: const Icon(Icons.home_outlined),
        ),
        title: const Text('ShopEase'),
        actions: [
          IconButton(
            tooltip: _showFilters ? 'Hide filters' : 'Show filters',
            onPressed: () => setState(() => _showFilters = !_showFilters),
            icon: AnimatedRotation(
              turns: _showFilters ? 0 : 0.5,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                _showFilters ? Icons.filter_alt : Icons.filter_alt_off_outlined,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Orders',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OrdersScreen()),
              );
            },
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          const CartIconButton(),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: productController.setSearchQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search name, category, or description...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                suffixIcon: hasQuery
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          productController.setSearchQuery('');
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
              ),
            ),
          ),
          const CategoryFilterBar(),
          const SizedBox(height: 4),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _showFilters
                ? const FilterPanel()
                : const SizedBox(width: double.infinity),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      products.isEmpty
                          ? 'No matches'
                          : '${products.length} product${products.length == 1 ? '' : 's'}'
                              '${category == ProductController.allCategory ? '' : ' in $category'}',
                      key: ValueKey(
                        '${products.length}-$category-${productController.sort}',
                      ),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                if (productController.hasActiveFilters)
                  TextButton.icon(
                    onPressed: () => _resetAll(productController),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Reset'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: productController.isLoading
                  ? const Center(
                      key: ValueKey('loading'),
                      child: CircularProgressIndicator(),
                    )
                  : products.isEmpty
                  ? EmptyState(
                      key: const ValueKey('empty'),
                      icon: Icons.search_off_rounded,
                      message: 'No products found',
                      subtitle:
                          'Adjust search, category, sort, or price range.',
                      action: TextButton.icon(
                        onPressed: () => _resetAll(productController),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset filters'),
                      ),
                    )
                  : LayoutBuilder(
                      key: ValueKey(
                        'grid-${productController.sort}-'
                        '${productController.priceRange.start}-'
                        '${productController.priceRange.end}',
                      ),
                      builder: (context, constraints) {
                        final columns = _crossAxisCount(constraints.maxWidth);
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.70,
                          ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            return ProductCard(product: products[index]);
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
