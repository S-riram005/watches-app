import 'package:flutter/material.dart';

/// Main product categories shown across Home and dedicated screens.
enum WatchCategory {
  mens('Men\'s', 'Men\'s Watches'),
  womens('Women\'s', 'Women\'s Watches'),
  smart('Smart', 'Smart Watches');

  final String shortLabel;
  final String fullLabel;
  const WatchCategory(this.shortLabel, this.fullLabel);
}

/// Selectable strap or case finish option for a watch.
class WatchFinish {
  final String name;
  final Color color;

  const WatchFinish({required this.name, required this.color});
}

/// Core data model representing a single luxury watch product.
class Watch {
  final String id;
  final String name;
  final String brand;
  final String referenceCode;
  final WatchCategory category;
  final String subTag; // e.g., Chronograph, Dive, Diamond, Titanium
  final double price;
  final double? originalPrice;
  final double rating;
  final int reviewCount;
  final String imageAsset;
  final bool hasDarkBackground;
  final bool isFeatured;
  final bool isNew;
  final String description;
  final List<WatchFinish> finishes;
  final List<String> caseSizes;
  final Map<String, String> specifications;

  const Watch({
    required this.id,
    required this.name,
    required this.brand,
    required this.referenceCode,
    required this.category,
    required this.subTag,
    required this.price,
    this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.imageAsset,
    this.hasDarkBackground = false,
    this.isFeatured = false,
    this.isNew = false,
    required this.description,
    required this.finishes,
    required this.caseSizes,
    required this.specifications,
  });

  /// Percentage discount when an original price is present.
  int? get discountPercent {
    if (originalPrice == null || originalPrice! <= price) return null;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }
}
