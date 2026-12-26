import 'package:flutter/material.dart';
import '../data/sample_watches.dart';
import '../models/watch.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/section_header.dart';
import '../widgets/watch_artwork.dart';
import '../widgets/watch_card.dart';
import 'mens_watches_screen.dart';
import 'product_detail_screen.dart';
import 'smart_watches_screen.dart';
import 'womens_watches_screen.dart';

/// 3. Home Dashboard — Luxury hero carousel, category portals, featured rail & curated grid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _heroController = PageController();
  final _searchController = TextEditingController();
  int _heroPage = 0;
  String _searchQuery = '';

  final List<_HeroSlide> _slides = [
    _HeroSlide(
      eyebrow: 'NEW COLLECTION 2026',
      title: 'Nocturne Skeleton\nEdition',
      subtitle: 'Exposed gilded gears in matte DLC titanium.',
      cta: 'Explore Collection',
      watch: SampleWatches.all[2], // Nocturne Skeleton
    ),
    _HeroSlide(
      eyebrow: 'HAUTE JOAILLERIE',
      title: 'Velours Onyx\nSquare',
      subtitle: 'Hand-cut black onyx & pavé diamond lugs.',
      cta: 'Discover Women\'s',
      watch: SampleWatches.all[5], // Velours Onyx
    ),
    _HeroSlide(
      eyebrow: 'TIMELESS HERITAGE',
      title: 'Soleil Gold\nSculptural',
      subtitle: 'Integrated brushed yellow gold craftsmanship.',
      cta: 'View Timepiece',
      watch: SampleWatches.all[6], // Soleil Gold
    ),
  ];

  @override
  void dispose() {
    _heroController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openWatch(Watch watch) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailScreen(watch: watch)),
    );
  }

  void _showNotificationsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.porcelain,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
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
              Text(
                'Private Boutique Alerts',
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
              const SizedBox(height: 14),
              const _AlertTile(
                icon: Icons.auto_awesome,
                title: '10% Welcome Privilege',
                subtitle: 'Apply promo code GOLD10 in your shopping cart.',
              ),
              const _AlertTile(
                icon: Icons.local_shipping_outlined,
                title: 'Complimentary Insured Delivery',
                subtitle: 'Free white-glove courier shipping on orders over \$1,000.',
              ),
              const _AlertTile(
                icon: Icons.verified_outlined,
                title: '2026 Nocturne Release',
                subtitle: 'Limited seasonal allocation now open for preview.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final userName = state.user?.name.split(' ').first ?? 'Collector';
    final featured = SampleWatches.featured;

    final query = _searchQuery.trim().toLowerCase();
    final filteredWatches = query.isEmpty
        ? SampleWatches.all
        : SampleWatches.all
            .where(
              (w) =>
                  w.name.toLowerCase().contains(query) ||
                  w.subTag.toLowerCase().contains(query) ||
                  w.category.fullLabel.toLowerCase().contains(query),
            )
            .toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Top Luxury App Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
                child: Row(
                  children: [
                    const AureliusLogo(
                      size: 28,
                      darkBackground: false,
                      showSubtitle: false,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _showNotificationsSheet,
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.obsidian,
                      ),
                    ),
                    IconButton(
                      onPressed: () => state.setTab(3),
                      icon: Badge(
                        isLabelVisible: state.cartCount > 0,
                        backgroundColor: AppColors.gold,
                        textColor: AppColors.obsidian,
                        label: Text('${state.cartCount}'),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.obsidian,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Greeting + Quick Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WELCOME, ${userName.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                        color: AppColors.goldDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Curated Horology',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: InputDecoration(
                        hintText: 'Search men\'s, women\'s, or smart watches...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // When user is searching, show live results directly
            if (query.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: SectionHeader(
                    eyebrow: 'Search Results',
                    title: '${filteredWatches.length} Found',
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => WatchCard(
                      watch: filteredWatches[index],
                      onTap: () => _openWatch(filteredWatches[index]),
                    ),
                    childCount: filteredWatches.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.68,
                  ),
                ),
              ),
            ] else ...[
              // Hero Editorial Banner Carousel
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    SizedBox(
                      height: 206,
                      child: PageView.builder(
                        controller: _heroController,
                        itemCount: _slides.length,
                        onPageChanged: (i) => setState(() => _heroPage = i),
                        itemBuilder: (context, index) {
                          final slide = _slides[index];
                          return _HeroBannerCard(
                            slide: slide,
                            onTap: () => _openWatch(slide.watch),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _heroPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 22 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color:
                                active ? AppColors.gold : AppColors.hairline,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              // Shop By Collection (Men's / Women's / Smart)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                  child: SectionHeader(
                    eyebrow: 'Departments',
                    title: 'Shop by Collection',
                    actionLabel: 'View All',
                    onAction: () => state.setTab(1),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _CategoryCard(
                          title: 'Men\'s',
                          subtitle: '4 Models',
                          imageAsset: 'assets/images/mens_skeleton.jpg',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const MensWatchesScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CategoryCard(
                          title: 'Women\'s',
                          subtitle: '4 Models',
                          imageAsset: 'assets/images/womens_noir.jpg',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const WomensWatchesScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CategoryCard(
                          title: 'Smart',
                          subtitle: '4 Models',
                          artworkWatch: SampleWatches.all[8],
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SmartWatchesScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Signature Featured Carousel
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 26, 16, 12),
                  child: SectionHeader(
                    eyebrow: 'Maison Icons',
                    title: 'Signature Timepieces',
                    actionLabel: 'See All',
                    onAction: () => state.setTab(1),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 256,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: featured.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (context, index) => WatchCard(
                      width: 174,
                      watch: featured[index],
                      onTap: () => _openWatch(featured[index]),
                    ),
                  ),
                ),
              ),

              // Brand Promise Strip
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 26, 16, 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.obsidian,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    children: [
                      _PromiseItem(
                        icon: Icons.workspace_premium_outlined,
                        label: 'Swiss\nCertified',
                      ),
                      _PromiseItem(
                        icon: Icons.verified_user_outlined,
                        label: '5-Year\nWarranty',
                      ),
                      _PromiseItem(
                        icon: Icons.local_shipping_outlined,
                        label: 'Insured\nDelivery',
                      ),
                      _PromiseItem(
                        icon: Icons.replay_rounded,
                        label: '30-Day\nReturns',
                      ),
                    ],
                  ),
                ),
              ),

              // Curated Grid of All Watches
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                  child: const SectionHeader(
                    eyebrow: 'Full Catalog',
                    title: 'Curated For You',
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => WatchCard(
                      watch: SampleWatches.all[index],
                      onTap: () => _openWatch(SampleWatches.all[index]),
                    ),
                    childCount: 6,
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
          ],
        ),
      ),
    );
  }
}

class _HeroSlide {
  final String eyebrow;
  final String title;
  final String subtitle;
  final String cta;
  final Watch watch;

  const _HeroSlide({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.watch,
  });
}

class _HeroBannerCard extends StatelessWidget {
  final _HeroSlide slide;
  final VoidCallback onTap;

  const _HeroBannerCard({required this.slide, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: AppColors.darkHeaderGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.gold.withValues(alpha: 0.45),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                right: -18,
                top: -10,
                bottom: -10,
                width: 205,
                child: Image.asset(
                  slide.watch.imageAsset,
                  fit: BoxFit.cover,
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
                      AppColors.obsidian.withValues(alpha: 0.12),
                    ],
                    stops: const [0.0, 0.54, 1.0],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      slide.eyebrow,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      slide.title,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 22,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onDarkPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 190,
                      child: Text(
                        slide.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          color: AppColors.onDarkSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        slide.cta.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: AppColors.obsidian,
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
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? imageAsset;
  final Watch? artworkWatch;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.subtitle,
    this.imageAsset,
    this.artworkWatch,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 124,
        decoration: BoxDecoration(
          gradient: AppColors.darkHeaderGradient,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.gold.withValues(alpha: 0.35),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (artworkWatch != null)
                WatchArtwork(watch: artworkWatch!)
              else if (imageAsset != null)
                Image.asset(imageAsset!, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.obsidian.withValues(alpha: 0.88),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onDarkPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.6,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromiseItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PromiseItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.gold, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.25,
              fontWeight: FontWeight.w500,
              color: AppColors.onDarkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _AlertTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.obsidian,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.gold, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12.5)),
    );
  }
}
