import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Sort options shared across Shop, Men's, Women's, and Smart Watches screens.
enum WatchSortOption {
  featured('Featured'),
  priceLowHigh('Price: Low to High'),
  priceHighLow('Price: High to Low'),
  topRated('Top Rated');

  final String label;
  const WatchSortOption(this.label);
}

/// Reusable search input + filter chips + sort modal sheet trigger.
class WatchFilterBar extends StatelessWidget {
  final String query;
  final ValueChanged<String> onQueryChanged;
  final List<String> tags;
  final String selectedTag;
  final ValueChanged<String> onTagSelected;
  final WatchSortOption sortOption;
  final double maxPrice;
  final double priceLimit;
  final void Function(WatchSortOption sort, double maxPrice) onApplyFilter;

  const WatchFilterBar({
    super.key,
    required this.query,
    required this.onQueryChanged,
    required this.tags,
    required this.selectedTag,
    required this.onTagSelected,
    required this.sortOption,
    required this.maxPrice,
    required this.priceLimit,
    required this.onApplyFilter,
  });

  @override
  Widget build(BuildContext context) {
    final hasCustomFilter =
        sortOption != WatchSortOption.featured || maxPrice < priceLimit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: onQueryChanged,
                  decoration: InputDecoration(
                    hintText: 'Search timepieces, styles...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => onQueryChanged(''),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Sort / Price Filter button
              InkWell(
                onTap: () => _openFilterSheet(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: hasCustomFilter
                        ? AppColors.obsidian
                        : AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: hasCustomFilter
                          ? AppColors.gold
                          : AppColors.hairline,
                    ),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    size: 20,
                    color: hasCustomFilter
                        ? AppColors.goldLight
                        : AppColors.obsidian,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: tags.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final tag = tags[index];
              final isSelected = tag == selectedTag;
              return ChoiceChip(
                label: Text(tag),
                selected: isSelected,
                onSelected: (_) => onTagSelected(tag),
                showCheckmark: false,
                selectedColor: AppColors.obsidian,
                backgroundColor: AppColors.white,
                side: BorderSide(
                  color: isSelected ? AppColors.gold : AppColors.hairline,
                ),
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: isSelected
                      ? AppColors.goldLight
                      : AppColors.inkSecondary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openFilterSheet(BuildContext context) {
    var tempSort = sortOption;
    var tempMaxPrice = maxPrice;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.porcelain,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.hairline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sort & Filter',
                        style: Theme.of(ctx).textTheme.headlineMedium,
                      ),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempSort = WatchSortOption.featured;
                            tempMaxPrice = priceLimit;
                          });
                        },
                        child: const Text(
                          'Reset',
                          style: TextStyle(color: AppColors.goldDark),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'SORT BY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: AppColors.goldDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: WatchSortOption.values.map((option) {
                      final active = option == tempSort;
                      return ChoiceChip(
                        label: Text(option.label),
                        selected: active,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setSheetState(() => tempSort = option),
                        selectedColor: AppColors.obsidian,
                        backgroundColor: AppColors.white,
                        side: BorderSide(
                          color: active ? AppColors.gold : AppColors.hairline,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? AppColors.goldLight
                              : AppColors.inkPrimary,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'MAX PRICE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: AppColors.goldDark,
                        ),
                      ),
                      Text(
                        'Up to ${formatPrice(tempMaxPrice)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.obsidian,
                        ),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(ctx).copyWith(
                      activeTrackColor: AppColors.gold,
                      inactiveTrackColor: AppColors.hairline,
                      thumbColor: AppColors.obsidian,
                      overlayColor: AppColors.goldTint,
                    ),
                    child: Slider(
                      value: tempMaxPrice,
                      min: 500,
                      max: priceLimit,
                      divisions: 12,
                      onChanged: (v) => setSheetState(() => tempMaxPrice = v),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        onApplyFilter(tempSort, tempMaxPrice);
                        Navigator.pop(ctx);
                      },
                      child: const Text('APPLY FILTERS'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Helper that filters and sorts any watch list consistently.
List<T> filterAndSortWatches<T>({
  required List<T> items,
  required String query,
  required String selectedTag,
  required WatchSortOption sortOption,
  required double maxPrice,
  required String Function(T) nameOf,
  required String Function(T) tagOf,
  required double Function(T) priceOf,
  required double Function(T) ratingOf,
}) {
  final q = query.trim().toLowerCase();
  final filtered = items.where((item) {
    final matchesQuery = q.isEmpty ||
        nameOf(item).toLowerCase().contains(q) ||
        tagOf(item).toLowerCase().contains(q);
    final matchesTag = selectedTag == 'All' || tagOf(item) == selectedTag;
    final matchesPrice = priceOf(item) <= maxPrice;
    return matchesQuery && matchesTag && matchesPrice;
  }).toList();

  switch (sortOption) {
    case WatchSortOption.priceLowHigh:
      filtered.sort((a, b) => priceOf(a).compareTo(priceOf(b)));
    case WatchSortOption.priceHighLow:
      filtered.sort((a, b) => priceOf(b).compareTo(priceOf(a)));
    case WatchSortOption.topRated:
      filtered.sort((a, b) => ratingOf(b).compareTo(ratingOf(a)));
    case WatchSortOption.featured:
      break;
  }
  return filtered;
}
