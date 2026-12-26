import 'package:flutter/widgets.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/watch.dart';

/// Central in-memory state controller powered by ChangeNotifier.
/// Manages authentication, wishlist, shopping cart, promo codes, and orders.
class AppState extends ChangeNotifier {
  UserProfile? _user;
  final Set<String> _wishlistIds = {'m1', 'w1'}; // Pre-seeded for rich first impression
  final List<CartItem> _cartItems = [];
  final List<WatchOrder> _orders = [];
  String? _promoCode;
  bool _notificationsEnabled = true;
  int _activeTabIndex = 0;

  static const double freeShippingThreshold = 1000;
  static const double standardShippingFee = 25;
  static const double expressShippingFee = 45;
  static const double taxRate = 0.05; // 5% luxury sales tax

  // ==================== GETTERS ====================
  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;
  int get activeTabIndex => _activeTabIndex;
  bool get notificationsEnabled => _notificationsEnabled;
  String? get promoCode => _promoCode;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<WatchOrder> get orders => List.unmodifiable(_orders);
  Set<String> get wishlistIds => Set.unmodifiable(_wishlistIds);

  int get wishlistCount => _wishlistIds.length;
  int get cartCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _cartItems.fold(0.0, (sum, item) => sum + item.lineTotal);

  double get discount {
    if (_promoCode == 'GOLD10') return subtotal * 0.10;
    if (_promoCode == 'AURELIUS' && subtotal >= 500) return 250;
    return 0;
  }

  double get shippingFee {
    if (_cartItems.isEmpty) return 0;
    return subtotal >= freeShippingThreshold ? 0 : standardShippingFee;
  }

  double get tax => ((subtotal - discount).clamp(0, double.infinity)) * taxRate;

  double get total =>
      (subtotal - discount).clamp(0, double.infinity) + shippingFee + tax;

  // ==================== NAVIGATION ====================
  void setTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  // ==================== AUTH ====================
  void signIn({required String email, String? name}) {
    final inferredName = name != null && name.trim().isNotEmpty
        ? name.trim()
        : _nameFromEmail(email);
    _user = UserProfile(
      name: inferredName,
      email: email.trim(),
      phone: '+1 (212) 555-0194',
      tier: 'Gold Concierge',
    );
    _activeTabIndex = 0;
    notifyListeners();
  }

  void continueAsGuest() {
    _user = const UserProfile(
      name: 'Valued Guest',
      email: 'guest@aurelius.watch',
      phone: 'Not added yet',
      tier: 'Collector Preview',
      isGuest: true,
    );
    _activeTabIndex = 0;
    notifyListeners();
  }

  void updateProfile({String? name, String? phone}) {
    if (_user == null) return;
    _user = _user!.copyWith(name: name, phone: phone);
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void signOut() {
    _user = null;
    _activeTabIndex = 0;
    notifyListeners();
  }

  String _nameFromEmail(String email) {
    final raw = email.split('@').first;
    final parts = raw.split(RegExp(r'[._-]+')).where((p) => p.isNotEmpty);
    final formatted = parts
        .map((p) => p[0].toUpperCase() + (p.length > 1 ? p.substring(1) : ''))
        .join(' ');
    return formatted.isEmpty ? 'Alexander Sterling' : formatted;
  }

  // ==================== WISHLIST ====================
  bool isWishlisted(String watchId) => _wishlistIds.contains(watchId);

  /// Returns true if the watch is now in the wishlist, false if removed.
  bool toggleWishlist(String watchId) {
    final added = _wishlistIds.add(watchId);
    if (!added) {
      _wishlistIds.remove(watchId);
    }
    notifyListeners();
    return added;
  }

  void clearWishlist() {
    _wishlistIds.clear();
    notifyListeners();
  }

  // ==================== CART ====================
  void addToCart(
    Watch watch, {
    String? finish,
    String? size,
    int quantity = 1,
  }) {
    final chosenFinish = finish ?? watch.finishes.first.name;
    final chosenSize = size ?? watch.caseSizes.first;
    final key = '${watch.id}|$chosenFinish|$chosenSize';

    final existingIndex = _cartItems.indexWhere((item) => item.key == key);
    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity += quantity;
    } else {
      _cartItems.add(
        CartItem(
          watch: watch,
          selectedFinish: chosenFinish,
          selectedSize: chosenSize,
          quantity: quantity,
        ),
      );
    }
    notifyListeners();
  }

  void updateQuantity(String itemKey, int delta) {
    final index = _cartItems.indexWhere((item) => item.key == itemKey);
    if (index < 0) return;

    final nextQty = _cartItems[index].quantity + delta;
    if (nextQty <= 0) {
      _cartItems.removeAt(index);
    } else {
      _cartItems[index].quantity = nextQty;
    }
    notifyListeners();
  }

  void removeFromCart(String itemKey) {
    _cartItems.removeWhere((item) => item.key == itemKey);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    _promoCode = null;
    notifyListeners();
  }

  // ==================== PROMO CODE ====================
  /// Validates demo promo codes GOLD10 (10% off) and AURELIUS ($250 off $500+).
  String? applyPromoCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) return 'Enter a promo code first.';
    if (code == 'GOLD10') {
      _promoCode = code;
      notifyListeners();
      return null;
    }
    if (code == 'AURELIUS') {
      if (subtotal < 500) {
        return 'AURELIUS requires a minimum order of \$500.';
      }
      _promoCode = code;
      notifyListeners();
      return null;
    }
    return 'Invalid code. Try GOLD10 or AURELIUS.';
  }

  void removePromoCode() {
    _promoCode = null;
    notifyListeners();
  }

  // ==================== ORDERS ====================
  WatchOrder placeOrder({
    required String shippingAddress,
    required String shippingMethod,
    required double shippingCost,
    required String paymentMethod,
  }) {
    final orderTotal =
        (subtotal - discount).clamp(0, double.infinity) + shippingCost + tax;
    final orderNumber = 48120 + _orders.length * 137;
    final order = WatchOrder(
      orderId: 'AUR-$orderNumber',
      placedAt: DateTime.now(),
      itemCount: cartCount,
      total: orderTotal,
      shippingAddress: shippingAddress,
      shippingMethod: shippingMethod,
      paymentMethod: paymentMethod,
    );
    _orders.insert(0, order);
    _cartItems.clear();
    _promoCode = null;
    notifyListeners();
    return order;
  }
}

/// Lightweight InheritedNotifier so any screen can read/listen to AppState
/// without external state-management packages.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context.');
    return scope!.notifier!;
  }
}
