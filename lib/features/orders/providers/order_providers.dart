import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/order_item_model.dart';
import '../data/models/order_model.dart';
import '../data/models/payment_record_model.dart';
import '../data/repositories/order_repository.dart';

final userOrdersProvider = Provider<List<OrderModel>>((ref) {
  return ref.watch(orderStoreProvider);
});

final orderDetailsProvider = Provider.family<OrderModel?, String>((ref, orderId) {
  for (final item in ref.watch(orderStoreProvider)) {
    if (item.id == orderId) return item;
  }
  return null;
});

final orderItemsProvider = Provider.family<List<OrderItemModel>, String>((ref, orderId) {
  return ref.watch(orderDetailsProvider(orderId))?.items ?? const [];
});

final paymentRecordProvider = Provider.family<PaymentRecordModel?, String>((ref, orderId) {
  for (final item in ref.watch(paymentStoreProvider)) {
    if (item.id == orderId) return item;
  }
  return null;
});
