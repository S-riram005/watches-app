import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_17/data/sample_watches.dart';
import 'package:flutter_application_17/state/app_state.dart';

void main() {
  group('AppState core shopping logic', () {
    test('signs in and signs out cleanly', () {
      final state = AppState();
      expect(state.isLoggedIn, isFalse);

      state.signIn(email: 'maya.patel@example.com');
      expect(state.isLoggedIn, isTrue);
      expect(state.user?.name, 'Maya Patel');

      state.signOut();
      expect(state.isLoggedIn, isFalse);
    });

    test('toggles wishlist items properly', () {
      final state = AppState();
      final initialCount = state.wishlistCount;
      final added = state.toggleWishlist('s1');
      expect(added, isTrue);
      expect(state.wishlistCount, initialCount + 1);

      final removed = state.toggleWishlist('s1');
      expect(removed, isFalse);
      expect(state.wishlistCount, initialCount);
    });

    test('manages cart quantities, promo codes, and checkout orders', () {
      final state = AppState();
      final watch = SampleWatches.all.first; // Sovereign Chrono Gold ($4,850)

      state.addToCart(watch, quantity: 1);
      expect(state.cartCount, 1);
      expect(state.subtotal, 4850);
      expect(state.shippingFee, 0); // Free over $1,000

      final key = state.cartItems.first.key;
      state.updateQuantity(key, 1);
      expect(state.cartCount, 2);
      expect(state.subtotal, 9700);

      final promoError = state.applyPromoCode('GOLD10');
      expect(promoError, isNull);
      expect(state.discount, 970);

      final order = state.placeOrder(
        shippingAddress: '742 Fifth Ave, New York 10019',
        shippingMethod: 'Standard Insured',
        shippingCost: 0,
        paymentMethod: 'Credit / Debit Card',
      );
      expect(order.orderId.startsWith('AUR-'), isTrue);
      expect(state.cartCount, 0);
      expect(state.orders.length, 1);
    });
  });
}
