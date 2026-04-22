import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/cart_action_controller.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/cart_summary.dart';

final cartActionControllerProvider =
    StateNotifierProvider<CartActionController, List<CartItemModel>>(
  (ref) => CartActionController(),
);

final cartItemsProvider = Provider<List<CartItemModel>>((ref) {
  return ref.watch(cartActionControllerProvider);
});

final cartSummaryProvider = Provider<CartSummary>((ref) {
  return CartSummary.fromItems(ref.watch(cartItemsProvider));
});

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartSummaryProvider).totalQuantity;
});
