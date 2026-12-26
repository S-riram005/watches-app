import 'package:flutter/material.dart';
import '../data/sample_watches.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/watch_artwork.dart';
import 'product_detail_screen.dart';

/// 8. Wishlist Screen — Manage saved luxury watches and move items straight to cart.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  void _confirmClear(BuildContext context, AppState state) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Clear Wishlist?',
          style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'Remove all saved timepieces from your wishlist?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              state.clearWishlist();
              Navigator.pop(ctx);
            },
            child: const Text(
              'Clear All',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final savedWatches = SampleWatches.all
        .where((w) => state.isWishlisted(w.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('WISHLIST'),
        actions: [
          if (savedWatches.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context, state),
              child: const Text(
                'Clear',
                style: TextStyle(
                  color: AppColors.goldDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: savedWatches.isEmpty
          ? LuxuryEmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Your Wishlist is Empty',
              message:
                  'Tap the heart icon on any watch to curate your personal collection.',
              actionLabel: 'Explore Watches',
              onAction: () => state.setTab(1),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              itemCount: savedWatches.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final watch = savedWatches[index];
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(watch: watch),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          // Thumbnail
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 88,
                              height: 98,
                              child: WatchArtwork(watch: watch),
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  watch.category.fullLabel.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                    color: AppColors.goldDark,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  watch.name,
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.obsidian,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  formatPrice(watch.price),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.obsidian,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 36,
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            state.addToCart(watch);
                                            state.toggleWishlist(watch.id);
                                            ScaffoldMessenger.of(context)
                                              ..hideCurrentSnackBar()
                                              ..showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    '${watch.name} moved to cart.',
                                                  ),
                                                  action: SnackBarAction(
                                                    label: 'VIEW CART',
                                                    onPressed: () =>
                                                        state.setTab(3),
                                                  ),
                                                ),
                                              );
                                          },
                                          icon: const Icon(
                                            Icons.shopping_bag_outlined,
                                            size: 14,
                                            color: AppColors.goldLight,
                                          ),
                                          label: const Text(
                                            'MOVE TO CART',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              letterSpacing: 0.9,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      onPressed: () {
                                        state.toggleWishlist(watch.id);
                                        ScaffoldMessenger.of(context)
                                          ..hideCurrentSnackBar()
                                          ..showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                '${watch.name} removed from wishlist.',
                                              ),
                                            ),
                                          );
                                      },
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: AppColors.inkMuted,
                                      ),
                                      tooltip: 'Remove',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
