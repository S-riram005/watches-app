import 'package:flutter/material.dart';
import '../data/sample_watches.dart';
import '../models/watch.dart';
import '../widgets/category_collection_view.dart';

/// 4. Men's Watches Screen — Dedicated editorial showcase with search & filters.
class MensWatchesScreen extends StatelessWidget {
  final bool showAppBar;
  const MensWatchesScreen({super.key, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    return CategoryCollectionView(
      title: 'Men\'s Watches',
      eyebrow: 'Heritage Collection',
      subtitle:
          'Precision chronographs, ceramic divers, and architectural skeletons.',
      bannerAsset: 'assets/images/mens_skeleton.jpg',
      watches: SampleWatches.byCategory(WatchCategory.mens),
      filterTags: const ['All', 'Chronograph', 'Dive', 'Automatic', 'Dress'],
      showAppBar: showAppBar,
    );
  }
}
