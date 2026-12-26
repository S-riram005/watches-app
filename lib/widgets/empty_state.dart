import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'gold_button.dart';

/// Refined empty state placeholder used in Wishlist, Cart, Search, and Orders.
class LuxuryEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const LuxuryEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.ivory,
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.45),
                  width: 1.2,
                ),
              ),
              child: Icon(icon, size: 36, color: AppColors.goldDark),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 26),
              GoldButton(
                label: actionLabel!,
                onPressed: onAction,
                expanded: false,
                height: 48,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
