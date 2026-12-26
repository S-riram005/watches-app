import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/gold_button.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/watch_artwork.dart';
import 'checkout_screen.dart';
import 'product_detail_screen.dart';

/// 9. Shopping Cart Screen — Quantities, swipe-to-remove, promo codes & order summary.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promoController = TextEditingController();
  String? _promoFeedback;
  bool _promoIsError = false;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromo(AppState state) {
    final error = state.applyPromoCode(_promoController.text);
    setState(() {
      if (error == null) {
        _promoIsError = false;
        _promoFeedback =
            'Promo code ${state.promoCode} applied successfully!';
      } else {
        _promoIsError = true;
        _promoFeedback = error;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final items = state.cartItems;
    final remainingForFreeShip =
        (AppState.freeShippingThreshold - state.subtotal)
            .clamp(0.0, AppState.freeShippingThreshold);
    final shippingProgress =
        (state.subtotal / AppState.freeShippingThreshold).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Text('CART (${state.cartCount})'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: state.clearCart,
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
      body: items.isEmpty
          ? LuxuryEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your Bag is Empty',
              message:
                  'Discover hand-crafted chronographs, diamond pieces, and luxury smartwatches.',
              actionLabel: 'Browse Collection',
              onAction: () => state.setTab(1),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                // Free Insured Shipping Progress Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.obsidian,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.local_shipping_outlined,
                            color: AppColors.gold,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              remainingForFreeShip == 0
                                  ? 'Complimentary insured shipping unlocked!'
                                  : 'Add ${formatPrice(remainingForFreeShip)} more for free insured shipping.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onDarkPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: shippingProgress,
                          minHeight: 5,
                          backgroundColor: AppColors.darkHairline,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Cart Items
                ...items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Dismissible(
                      key: ValueKey(item.key),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => state.removeFromCart(item.key),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 22),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.hairline),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(
                                    watch: item.watch,
                                  ),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: 82,
                                  height: 92,
                                  child: WatchArtwork(watch: item.watch),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.watch.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontFamily: 'Georgia',
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.obsidian,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () =>
                                            state.removeFromCart(item.key),
                                        child: const Padding(
                                          padding: EdgeInsets.all(2),
                                          child: Icon(
                                            Icons.close,
                                            size: 18,
                                            color: AppColors.inkMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${item.selectedFinish}  •  ${item.selectedSize}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      QuantityStepper(
                                        compact: true,
                                        quantity: item.quantity,
                                        onDecrement: () => state
                                            .updateQuantity(item.key, -1),
                                        onIncrement: () =>
                                            state.updateQuantity(item.key, 1),
                                      ),
                                      Text(
                                        formatPrice(item.lineTotal),
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.obsidian,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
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
                }),
                const SizedBox(height: 6),

                // Promo Code Input
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PROMO CODE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: AppColors.goldDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _promoController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                hintText: 'Try GOLD10 or AURELIUS',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () => _applyPromo(state),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 13,
                              ),
                            ),
                            child: const Text('APPLY'),
                          ),
                        ],
                      ),
                      if (_promoFeedback != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _promoFeedback!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _promoIsError
                                      ? AppColors.error
                                      : AppColors.success,
                                ),
                              ),
                            ),
                            if (state.promoCode != null)
                              TextButton(
                                onPressed: () {
                                  state.removePromoCode();
                                  _promoController.clear();
                                  setState(() => _promoFeedback = null);
                                },
                                child: const Text('Remove'),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Detailed Order Summary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Subtotal',
                        value: formatPrice(state.subtotal),
                      ),
                      if (state.discount > 0)
                        _SummaryRow(
                          label: 'Promo (${state.promoCode})',
                          value: '-${formatPrice(state.discount)}',
                          valueColor: AppColors.success,
                        ),
                      _SummaryRow(
                        label: 'Insured Shipping',
                        value: state.shippingFee == 0
                            ? 'FREE'
                            : formatPrice(state.shippingFee),
                        valueColor: state.shippingFee == 0
                            ? AppColors.success
                            : null,
                      ),
                      _SummaryRow(
                        label: 'Estimated Tax (5%)',
                        value: formatPrice(state.tax),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Estimated Total',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: AppColors.obsidian,
                            ),
                          ),
                          Text(
                            formatPrice(state.total),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.obsidian,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

      // Sticky Checkout Button
      bottomNavigationBar: items.isEmpty
          ? null
          : Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.hairline)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: GoldButton(
                    label: 'Checkout  •  ${formatPrice(state.total)}',
                    icon: Icons.lock_outline_rounded,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CheckoutScreen(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.inkSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.obsidian,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
