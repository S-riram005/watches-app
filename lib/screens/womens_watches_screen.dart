import 'package:flutter/material.dart';
import '../data/sample_watches.dart';
import '../models/watch.dart';
import '../widgets/category_collection_view.dart';

/// 5. Women's Watches Screen — Haute joaillerie watches with diamond & pearl dials.
class WomensWatchesScreen extends StatelessWidget {
  final bool showAppBar;
  const WomensWatchesScreen({super.key, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    return CategoryCollectionView(
      title: 'Women\'s Watches',
      eyebrow: 'Lumiere Atelier',
      subtitle:
          'Mother-of-pearl, black onyx, diamond bezels, and sculpted gold links.',
      bannerAsset: 'assets/images/womens_noir.jpg',
      watches: SampleWatches.byCategory(WatchCategory.womens),
      filterTags: const ['All', 'Pearl', 'Diamond', 'Gold', 'Minimalist'],
      showAppBar: showAppBar,
    );
  }
}
