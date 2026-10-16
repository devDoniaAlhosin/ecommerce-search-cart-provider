import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/product_controller.dart';

/// Sort chips + price range slider for enhanced product filtering.
class FilterPanel extends StatelessWidget {
  const FilterPanel({super.key});

  static const _sortLabels = <ProductSort, String>{
    ProductSort.featured: 'Featured',
    ProductSort.priceLowHigh: 'Price ↑',
    ProductSort.priceHighLow: 'Price ↓',
    ProductSort.nameAZ: 'Name A–Z',
  };

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProductController>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final range = controller.priceRange;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune, size: 18, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Sort & price',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (controller.hasActiveFilters)
                TextButton(
                  onPressed: controller.resetFilters,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Clear all'),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: ProductSort.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final sort = ProductSort.values[index];
                final selected = controller.sort == sort;

                return Center(
                  child: GestureDetector(
                    onTap: () => controller.setSort(sort),
                    child: AnimatedScale(
                      scale: selected ? 1.03 : 1.0,
                      duration: const Duration(milliseconds: 180),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? colorScheme.secondaryContainer
                              : colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? colorScheme.secondary
                                : colorScheme.outlineVariant,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _sortLabels[sort]!,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? colorScheme.onSecondaryContainer
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Price range',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  '\$${range.start.toStringAsFixed(0)}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 16,
                    ),
                    rangeThumbShape: const RoundRangeSliderThumbShape(
                      enabledThumbRadius: 10,
                    ),
                  ),
                  child: RangeSlider(
                    values: range,
                    min: controller.catalogMinPrice,
                    max: controller.catalogMaxPrice,
                    divisions: 20,
                    labels: RangeLabels(
                      '\$${range.start.toStringAsFixed(0)}',
                      '\$${range.end.toStringAsFixed(0)}',
                    ),
                    onChanged: controller.setPriceRange,
                  ),
                ),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '\$${range.end.toStringAsFixed(0)}',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
