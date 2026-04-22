import 'package:state_notifier/state_notifier.dart';

import '../data/models/cart_item_model.dart';
import '../data/models/product_model.dart';

class CartActionController extends StateNotifier<List<CartItemModel>> {
  CartActionController() : super(const []);

  void addProduct(ProductModel product, {int quantity = 1}) {
    final index = state.indexWhere((item) => item.productId == product.id);

    if (index == -1) {
      state = [
        CartItemModel.fromProduct(product, quantity: quantity),
        ...state,
      ];
      return;
    }

    final current = state[index];
    final nextQuantity = current.quantity + quantity;

    final next = current.copyWith(
      quantity: nextQuantity > current.stock ? current.stock : nextQuantity,
    );

    final copy = [...state]..[index] = next;
    state = copy;
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }

    final index = state.indexWhere((item) => item.productId == productId);
    if (index == -1) return;

    final current = state[index];
    final safeQuantity = quantity > current.stock ? current.stock : quantity;

    final copy = [...state]..[index] = current.copyWith(quantity: safeQuantity);
    state = copy;
  }

  void removeItem(String productId) {
    state = state.where((item) => item.productId != productId).toList();
  }

  void clear() {
    state = const [];
  }
}