import 'order_item_model.dart';
import 'shipping_info_model.dart';

class OrderModel {
  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.total,
    required this.paymentStatus,
    required this.orderStatus,
    required this.createdAt,
    required this.shippingInfo,
  });

  final String id;
  final String userId;
  final List<OrderItemModel> items;
  final double subtotal;
  final double total;
  final String paymentStatus;
  final String orderStatus;
  final DateTime createdAt;
  final ShippingInfoModel? shippingInfo;

  String get formattedSubtotal => '৳${subtotal.toStringAsFixed(subtotal % 1 == 0 ? 0 : 2)}';
  String get formattedTotal => '৳${total.toStringAsFixed(total % 1 == 0 ? 0 : 2)}';
}
