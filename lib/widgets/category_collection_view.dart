import 'package:flutter/material.dart';
import '../models/watch.dart';
import '../screens/product_detail_screen.dart';
import '../theme/app_theme.dart';
import 'empty_state.dart';
import 'filter_bar.dart';
import 'watch_artwork.dart';
import 'watch_card.dart';

/// Shared collection screen body powering Men's, Women's, and Smart Watches.
/// Gives each category its own editorial banner, search, tag filters, and sort sheet.
class CategoryCollectionView extends StatefulWidget {
  final String title;
  final String eyebrow;
  final String subtitle;
  final String bannerAsset;
  final List<Watch> watches;
  final List<String> filterTags;
  final bool showAppBar;

  const CategoryCollectionView({
    super.key,
    required this.title,
    required this.eyebrow,
    required this.subtitle,
    required this.bannerAsset,
    required this.watches,
    required this.filterTags,
    this.showAppBar = true,
  });

  @override
  State<CategoryCollectionView> createState() => _CategoryCollectionViewState();
}

class _CategoryCollectionViewState extends State<CategoryCollectionView> {
  String _query = '';
  String _selectedTag = 'All';
  WatchSortOption _sortOption = WatchSortOption.featured;
  static const double _priceLimit = 7000;
  double _maxPrice = _priceLimit;

  @override
  Widget build(BuildContext context) {
    final results = filterAndSortWatches<Watch>(
      items: widget.watches,
      query: _query,
      selectedTag: _selectedTag,
      sortOption: _sortOption,
      maxPrice: _maxPrice,
      nameOf: (w) => '${w.name} ${w.description}',
      tagOf: (w) => w.subTag,
      priceOf: (w) => w.price,
      ratingOf: (w) => w.rating,
    );

    final body = CustomScrollView(
      slivers: [
        // Editorial Dark & Gold Collection Banner
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            height: 146,
            decoration: BoxDecoration(
              gradient: AppColors.darkHeaderGradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    right: -12,
                    top: -8,
                    bottom: -8,
                    width: 165,
                    child: Opacity(
                      opacity: 0.92,
                      child: widget.watches.isNotEmpty
                          ? WatchArtwork(watch: widget.watches.first)
                          : Image.asset(
                              widget.bannerAsset,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          AppColors.obsidian,
                          AppColors.obsidian.withValues(alpha: 0.94),
                          AppColors.obsidian.withValues(alpha: 0.15),
                        ],
                        stops: const [0.0, 0.56, 1.0],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.eyebrow.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.0,
                            color: AppColors.gold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onDarkPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 210,
                          child: Text(
                            widget.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.35,
                              color: AppColors.onDarkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Search, Chips, and Filter Bar
        SliverToBoxAdapter(
          child: WatchFilterBar(
            query: _query,
            onQueryChanged: (v) => setState(() => _query = v),
            tags: widget.filterTags,
            selectedTag: _selectedTag,
            onTagSelected: (t) => setState(() => _selectedTag = t),
            sortOption: _sortOption,
            maxPrice: _maxPrice,
            priceLimit: _priceLimit,
            onApplyFilter: (sort, price) => setState(() {
              _sortOption = sort;
              _maxPrice = price;
            }),
          ),
        ),

        // Count Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${results.length} ${results.length == 1 ? 'TIMEPIECE' : 'TIMEPIECES'}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: AppColors.inkSecondary,
                  ),
                ),
                Text(
                  _sortOption.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldDark,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Grid or Empty State
        if (results.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: LuxuryEmptyState(
              icon: Icons.search_off_rounded,
              title: 'No Matching Watches',
              message:
                  'Try clearing your search term or widening the price filter.',
              actionLabel: 'Clear Filters',
              onAction: () => setState(() {
                _query = '';
                _selectedTag = 'All';
                _sortOption = WatchSortOption.featured;
                _maxPrice = _priceLimit;
              }),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final watch = results[index];
                  return WatchCard(
                    watch: watch,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(watch: watch),
                      ),
                    ),
                  );
                },
                childCount: results.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.68,
              ),
            ),
          ),
      ],
    );

    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title.toUpperCase())),
      body: body,
    );
  }
}
