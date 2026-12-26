import 'package:flutter/material.dart';
import '../models/watch.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'watch_artwork.dart';

/// Reusable luxury watch product card used in Home grids, carousels, and category pages.
class WatchCard extends StatelessWidget {
  final Watch watch;
  final VoidCallback onTap;
  final double? width;

  const WatchCard({
    super.key,
    required this.watch,
    required this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isFav = state.isWishlisted(watch.id);
    final discount = watch.discountPercent;

    final cardContent = Container(
      width: width,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image Header
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(13),
                      ),
                      child: Container(
                        color: watch.hasDarkBackground
                            ? AppColors.obsidian
                            : AppColors.ivory,
                        child: Hero(
                          tag: 'watch_${watch.id}',
                          child: WatchArtwork(watch: watch),
                        ),
                      ),
                    ),
                    // Top-left badge (NEW or % OFF)
                    if (watch.isNew || discount != null)
                      Positioned(
                        top: 9,
                        left: 9,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: watch.isNew
                                ? AppColors.obsidian.withValues(alpha: 0.88)
                                : AppColors.gold,
                            borderRadius: BorderRadius.circular(6),
                            border: watch.isNew
                                ? Border.all(
                                    color: AppColors.gold.withValues(alpha: 0.7),
                                    width: 0.8,
                                  )
                                : null,
                          ),
                          child: Text(
                            watch.isNew ? 'NEW' : '-$discount%',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                              color: watch.isNew
                                  ? AppColors.goldLight
                                  : AppColors.obsidian,
                            ),
                          ),
                        ),
                      ),
                    // Top-right Wishlist Heart Button
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            final added = state.toggleWishlist(watch.id);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    added
                                        ? '${watch.name} saved to wishlist.'
                                        : '${watch.name} removed from wishlist.',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: watch.hasDarkBackground
                                  ? AppColors.obsidian.withValues(alpha: 0.65)
                                  : AppColors.white.withValues(alpha: 0.88),
                            ),
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              size: 16,
                              color: isFav
                                  ? AppColors.gold
                                  : (watch.hasDarkBackground
                                      ? AppColors.onDarkPrimary
                                      : AppColors.obsidian),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Product Info Footer
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            watch.subTag.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: AppColors.goldDark,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          watch.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      watch.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.obsidian,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formatPrice(watch.price),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.obsidian,
                                  fontFeatures: [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              if (watch.originalPrice != null)
                                Text(
                                  formatPrice(watch.originalPrice!),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.inkMuted,
                                    decoration: TextDecoration.lineThrough,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Quick Add to Cart Button
                        InkWell(
                          onTap: () {
                            state.addToCart(watch);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Added ${watch.name} to cart.',
                                  ),
                                  action: SnackBarAction(
                                    label: 'VIEW CART',
                                    onPressed: () {
                                      state.setTab(3);
                                      Navigator.of(context)
                                          .popUntil((r) => r.isFirst);
                                    },
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                          },
                          borderRadius: BorderRadius.circular(9),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.obsidian,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.add_shopping_cart_outlined,
                              size: 16,
                              color: AppColors.goldLight,
                            ),
                          ),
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

    return cardContent;
  }
}


