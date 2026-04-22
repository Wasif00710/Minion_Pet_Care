import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../shop/providers/cart_providers.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart';
import '../models/payment_record_model.dart';
import '../models/shipping_info_model.dart';

class OrderStore extends StateNotifier<List<OrderModel>> {
  OrderStore() : super(const []);

  void addOrder(OrderModel order) {
    state = [order, ...state];
  }

  void updateOrder(
    String orderId, {
    String? paymentStatus,
    String? orderStatus,
  }) {
    state = [
      for (final order in state)
        if (order.id == orderId)
          OrderModel(
            id: order.id,
            userId: order.userId,
            items: order.items,
            subtotal: order.subtotal,
            total: order.total,
            paymentStatus: paymentStatus ?? order.paymentStatus,
            orderStatus: orderStatus ?? order.orderStatus,
            createdAt: order.createdAt,
            shippingInfo: order.shippingInfo,
          )
        else
          order,
    ];
  }
}

class PaymentStore extends StateNotifier<List<PaymentRecordModel>> {
  PaymentStore() : super(const []);

  void upsert(PaymentRecordModel payment) {
    state = [payment, ...state.where((item) => item.id != payment.id)];
  }
}

final orderStoreProvider =
    StateNotifierProvider<OrderStore, List<OrderModel>>(
  (ref) => OrderStore(),
);

final paymentStoreProvider =
    StateNotifierProvider<PaymentStore, List<PaymentRecordModel>>(
  (ref) => PaymentStore(),
);

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => OrderRepository(ref),
);

class OrderRepository {
  OrderRepository(this.ref);

  final Ref ref;

  Future<String> createPendingOrder({
    required ShippingInfoModel shippingInfo,
  }) async {
    final user = ref.read(authUserProvider)!;
    final summary = ref.read(cartSummaryProvider);
    final orderId = 'order_${DateTime.now().millisecondsSinceEpoch}';

    final items = summary.items
        .map((item) => OrderItemModel.fromCartItem(item, orderId: orderId))
        .toList();

    final order = OrderModel(
      id: orderId,
      userId: user.uid,
      items: items,
      subtotal: summary.subtotal,
      total: summary.subtotal,
      paymentStatus: 'checkout_pending',
      orderStatus: 'pending_payment',
      createdAt: DateTime.now(),
      shippingInfo: shippingInfo,
    );

    ref.read(orderStoreProvider.notifier).addOrder(order);

    ref.read(paymentStoreProvider.notifier).upsert(
          PaymentRecordModel(
            id: orderId,
            orderId: orderId,
            userId: user.uid,
            provider: 'stripe',
            status: 'checkout_pending',
            checkoutUrl: '',
            checkoutSessionId: '',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

    return orderId;
  }

  void markPaid(String orderId, String sessionId) {
    ref.read(orderStoreProvider.notifier).updateOrder(
          orderId,
          paymentStatus: 'paid',
          orderStatus: 'confirmed',
        );

    PaymentRecordModel? existing;
    for (final item in ref.read(paymentStoreProvider)) {
      if (item.id == orderId) {
        existing = item;
        break;
      }
    }

    ref.read(paymentStoreProvider.notifier).upsert(
          PaymentRecordModel(
            id: orderId,
            orderId: orderId,
            userId: existing?.userId ?? 'demo-user',
            provider: 'stripe',
            status: 'paid',
            checkoutUrl: existing?.checkoutUrl ?? '',
            checkoutSessionId: sessionId,
            createdAt: existing?.createdAt ?? DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

    ref.read(cartActionControllerProvider.notifier).clear();
  }

  void markCancelled(String orderId) {
    ref.read(orderStoreProvider.notifier).updateOrder(
          orderId,
          paymentStatus: 'checkout_cancelled',
          orderStatus: 'pending_payment',
        );
  }
}