/// Mock signed-in customer profile stored in memory.
class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String tier;
  final bool isGuest;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    this.tier = 'Gold Concierge',
    this.isGuest = false,
  });

  /// Returns up to two initials for the monogram avatar.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'A';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? tier,
    bool? isGuest,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      tier: tier ?? this.tier,
      isGuest: isGuest ?? this.isGuest,
    );
  }
}

/// Completed order record displayed on the Order Confirmation & Profile screens.
class WatchOrder {
  final String orderId;
  final DateTime placedAt;
  final int itemCount;
  final double total;
  final String shippingAddress;
  final String shippingMethod;
  final String paymentMethod;
  final String status;

  const WatchOrder({
    required this.orderId,
    required this.placedAt,
    required this.itemCount,
    required this.total,
    required this.shippingAddress,
    required this.shippingMethod,
    required this.paymentMethod,
    this.status = 'Order Confirmed',
  });
}
