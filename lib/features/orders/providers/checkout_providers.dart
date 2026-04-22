import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/checkout_controller.dart';
import '../data/models/shipping_info_model.dart';
import '../data/services/stripe_checkout_service.dart';

class CheckoutDraftNotifier extends StateNotifier<ShippingInfoModel> {
  CheckoutDraftNotifier() : super(const ShippingInfoModel.empty());

  void setDraft(ShippingInfoModel value) {
    state = value;
  }
}

final checkoutDraftProvider =
    StateNotifierProvider<CheckoutDraftNotifier, ShippingInfoModel>(
  (ref) => CheckoutDraftNotifier(),
);

final stripeCheckoutServiceProvider = Provider<StripeCheckoutService>(
  (ref) => StripeCheckoutService(),
);

final checkoutControllerProvider =
    StateNotifierProvider<CheckoutController, AsyncValue<void>>(
  (ref) => CheckoutController(ref),
);