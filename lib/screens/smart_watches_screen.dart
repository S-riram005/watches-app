import 'package:flutter/material.dart';
import '../data/sample_watches.dart';
import '../models/watch.dart';
import '../widgets/category_collection_view.dart';

/// 6. Smart Watches Screen — Luxury connected timepieces engineered in titanium & gold.
class SmartWatchesScreen extends StatelessWidget {
  final bool showAppBar;
  const SmartWatchesScreen({super.key, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    return CategoryCollectionView(
      title: 'Smart Watches',
      eyebrow: 'Connected Horology',
      subtitle:
          'Sapphire AMOLED displays paired with ECG, GPS, and multi-day battery.',
      bannerAsset: 'assets/images/mens_dress.jpg',
      watches: SampleWatches.byCategory(WatchCategory.smart),
      filterTags: const ['All', 'Titanium', 'AMOLED', 'Sport', 'Health'],
      showAppBar: showAppBar,
    );
  }
}
