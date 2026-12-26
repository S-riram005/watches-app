import 'package:flutter/material.dart';
import '../models/watch.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gold_button.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/watch_artwork.dart';

/// 7. Product Details Screen — Full showcase, finish/size picker, specs, quantity & Add to Cart.
class ProductDetailScreen extends StatefulWidget {
  final Watch watch;

  const ProductDetailScreen({super.key, required this.watch});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _selectedFinish;
  late String _selectedSize;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedFinish = widget.watch.finishes.first.name;
    _selectedSize = widget.watch.caseSizes.first;
  }

  void _addToCart() {
    final state = AppStateScope.of(context);
    state.addToCart(
      widget.watch,
      finish: _selectedFinish,
      size: _selectedSize,
      quantity: _quantity,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Added $_quantity × ${widget.watch.name} ($_selectedFinish) to cart.',
          ),
          action: SnackBarAction(
            label: 'VIEW CART',
            onPressed: () {
              state.setTab(3);
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final watch = widget.watch;
    final state = AppStateScope.of(context);
    final isFav = state.isWishlisted(watch.id);
    final discount = watch.discountPercent;

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: CustomScrollView(
        slivers: [
          // Hero Watch Image App Bar
          SliverAppBar(
            expandedHeight: 370,
            pinned: true,
            backgroundColor:
                watch.hasDarkBackground ? AppColors.obsidian : AppColors.ivory,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: AppColors.obsidian.withValues(alpha: 0.65),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: AppColors.onDarkPrimary,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CircleAvatar(
                  backgroundColor: AppColors.obsidian.withValues(alpha: 0.65),
                  child: IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: isFav ? AppColors.gold : AppColors.onDarkPrimary,
                    ),
                    onPressed: () {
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
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: watch.hasDarkBackground
                        ? AppColors.obsidian
                        : AppColors.ivory,
                    child: Hero(
                      tag: 'watch_${watch.id}',
                      child: WatchArtwork(watch: watch),
                    ),
                  ),
                  // Bottom soft fade to blend into porcelain card
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 30,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.porcelain,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Eyebrow + Rating
                  Row(
                    children: [
                      Text(
                        '${watch.category.shortLabel.toUpperCase()}  •  ${watch.subTag.toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          color: AppColors.goldDark,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${watch.rating.toStringAsFixed(1)} (${watch.reviewCount} reviews)',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Product Name & Reference
                  Text(
                    watch.name,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 27,
                      fontWeight: FontWeight.w600,
                      color: AppColors.obsidian,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ref. ${watch.referenceCode}',
                    style: const TextStyle(
                      fontSize: 12,
                      letterSpacing: 1.0,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Price Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        formatPrice(watch.price),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.obsidian,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (watch.originalPrice != null) ...[
                        const SizedBox(width: 10),
                        Text(
                          formatPrice(watch.originalPrice!),
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.inkMuted,
                            decoration: TextDecoration.lineThrough,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                      if (discount != null) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'SAVE $discount%',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: AppColors.obsidian,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Strap / Finish Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'STRAP & FINISH',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                      Text(
                        _selectedFinish,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.obsidian,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: watch.finishes.map((finish) {
                      final active = finish.name == _selectedFinish;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedFinish = finish.name),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.obsidian
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color:
                                  active ? AppColors.gold : AppColors.hairline,
                              width: active ? 1.4 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: finish.color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.black26,
                                    width: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                finish.name,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? AppColors.goldLight
                                      : AppColors.obsidian,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Case Size Selector
                  const Text(
                    'CASE SIZE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: watch.caseSizes.map((size) {
                      final active = size == _selectedSize;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(size),
                          selected: active,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _selectedSize = size),
                          selectedColor: AppColors.obsidian,
                          backgroundColor: AppColors.white,
                          side: BorderSide(
                            color: active ? AppColors.gold : AppColors.hairline,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? AppColors.goldLight
                                : AppColors.obsidian,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Description
                  const Text(
                    'THE STORY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: AppColors.goldDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    watch.description,
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.58,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Technical Specifications Card
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SPECIFICATIONS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: AppColors.goldDark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...watch.specifications.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 130,
                                  child: Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.inkMuted,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.value,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.obsidian,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Sticky Bottom Bar with Quantity Stepper + Add to Cart
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.hairline)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                QuantityStepper(
                  quantity: _quantity,
                  onDecrement: () {
                    if (_quantity > 1) setState(() => _quantity--);
                  },
                  onIncrement: () => setState(() => _quantity++),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GoldButton(
                    label: 'Add  •  ${formatPrice(watch.price * _quantity)}',
                    icon: Icons.shopping_bag_outlined,
                    height: 48,
                    onPressed: _addToCart,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
