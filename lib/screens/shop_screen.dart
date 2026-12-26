import 'package:flutter/material.dart';
import '../data/sample_watches.dart';
import '../models/watch.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/watch_card.dart';
import 'mens_watches_screen.dart';
import 'product_detail_screen.dart';
import 'smart_watches_screen.dart';
import 'womens_watches_screen.dart';

/// Unified Shop tab allowing instant switching across All, Men's, Women's, and Smart Watches.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('COLLECTIONS'),
          bottom: const TabBar(
            labelColor: AppColors.obsidian,
            unselectedLabelColor: AppColors.inkMuted,
            indicatorColor: AppColors.gold,
            indicatorWeight: 2.5,
            labelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Men\'s'),
              Tab(text: 'Women\'s'),
              Tab(text: 'Smart'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _AllWatchesTab(),
            MensWatchesScreen(showAppBar: false),
            WomensWatchesScreen(showAppBar: false),
            SmartWatchesScreen(showAppBar: false),
          ],
        ),
      ),
    );
  }
}

class _AllWatchesTab extends StatefulWidget {
  const _AllWatchesTab();

  @override
  State<_AllWatchesTab> createState() => _AllWatchesTabState();
}

class _AllWatchesTabState extends State<_AllWatchesTab> {
  String _query = '';
  String _selectedTag = 'All';
  WatchSortOption _sortOption = WatchSortOption.featured;
  static const double _priceLimit = 7000;
  double _maxPrice = _priceLimit;

  @override
  Widget build(BuildContext context) {
    final results = filterAndSortWatches<Watch>(
      items: SampleWatches.all,
      query: _query,
      selectedTag: _selectedTag,
      sortOption: _sortOption,
      maxPrice: _maxPrice,
      nameOf: (w) => '${w.name} ${w.category.fullLabel}',
      tagOf: (w) => w.category.shortLabel,
      priceOf: (w) => w.price,
      ratingOf: (w) => w.rating,
    );

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 14)),
        SliverToBoxAdapter(
          child: WatchFilterBar(
            query: _query,
            onQueryChanged: (v) => setState(() => _query = v),
            tags: const ['All', 'Men\'s', 'Women\'s', 'Smart'],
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
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${results.length} TIMEPIECES',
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
        if (results.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: LuxuryEmptyState(
              icon: Icons.search_off_rounded,
              title: 'No Matches Found',
              message: 'Adjust your search or reset filters to view all watches.',
              actionLabel: 'Reset Filters',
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
                (context, index) => WatchCard(
                  watch: results[index],
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ProductDetailScreen(watch: results[index]),
                    ),
                  ),
                ),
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
  }
}
