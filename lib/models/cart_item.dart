import 'watch.dart';

/// Represents a watch added to the shopping cart with user-selected options.
class CartItem {
  final Watch watch;
  final String selectedFinish;
  final String selectedSize;
  int quantity;

  CartItem({
    required this.watch,
    required this.selectedFinish,
    required this.selectedSize,
    this.quantity = 1,
  });

  /// Unique key combining watch ID, finish, and case size so variants stay separate.
  String get key => '${watch.id}|$selectedFinish|$selectedSize';

  double get lineTotal => watch.price * quantity;
}
