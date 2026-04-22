import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/shipping_info_model.dart';
import '../data/repositories/order_repository.dart';
import '../providers/checkout_providers.dart';

class CheckoutLaunchResult {
  const CheckoutLaunchResult({
    required this.orderId,
    required this.checkoutUrl,
    required this.sessionId,
  });

  final String orderId;
  final String checkoutUrl;
  final String sessionId;
}

class CheckoutController extends StateNotifier<AsyncValue<void>> {
  CheckoutController(this.ref) : super(const AsyncData(null));

  final Ref ref;

  void reset() {
    state = const AsyncData(null);
  }

  Future<CheckoutLaunchResult?> startCheckout({
    required ShippingInfoModel shippingInfo,
  }) async {
    state = const AsyncLoading();

    try {
      ref.read(checkoutDraftProvider.notifier).setDraft(shippingInfo);

      final orderId = await ref
          .read(orderRepositoryProvider)
          .createPendingOrder(shippingInfo: shippingInfo);

      final session = await ref
          .read(stripeCheckoutServiceProvider)
          .createCheckoutSession(orderId: orderId);

      state = const AsyncData(null);

      return CheckoutLaunchResult(
        orderId: orderId,
        checkoutUrl: session.checkoutUrl,
        sessionId: session.sessionId,
      );
    } catch (error, stack) {
      state = AsyncError(error, stack);
      return null;
    }
  }
}