import 'cart_item_model.dart';

class CartSummary {
  const CartSummary({required this.items, required this.totalQuantity, required this.subtotal});

  final List<CartItemModel> items;
  final int totalQuantity;
  final double subtotal;

  bool get isEmpty => items.isEmpty;
  String get formattedSubtotal => '৳${subtotal.toStringAsFixed(subtotal % 1 == 0 ? 0 : 2)}';

  factory CartSummary.fromItems(List<CartItemModel> items) {
    return CartSummary(
      items: items,
      totalQuantity: items.fold(0, (sum, item) => sum + item.quantity),
      subtotal: items.fold(0, (sum, item) => sum + item.totalPrice),
    );
  }
}
