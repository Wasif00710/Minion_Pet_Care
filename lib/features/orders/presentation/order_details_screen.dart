import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../providers/order_providers.dart';

class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderDetailsProvider(orderId));
    final payment = ref.watch(paymentRecordProvider(orderId));
    if (order == null) {
      return const Scaffold(body: Center(child: Text('Order not found')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order #${order.id}', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Payment Status: ${order.paymentStatus}'),
                  Text('Order Status: ${order.orderStatus}'),
                  Text('Subtotal: ${order.formattedSubtotal}'),
                  Text('Total: ${order.formattedTotal}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Items', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...order.items.map((item) => Card(
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text('${item.quantity} × ${item.formattedUnitPrice}'),
                  trailing: Text(item.formattedTotalPrice),
                ),
              )),
          const SizedBox(height: 14),
          Text('Shipping', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: order.shippingInfo == null
                  ? const Text('No shipping info saved')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.shippingInfo!.fullName),
                        Text(order.shippingInfo!.email),
                        Text(order.shippingInfo!.phone),
                        Text(order.shippingInfo!.addressLine),
                        Text('${order.shippingInfo!.area}, ${order.shippingInfo!.city}'),
                        if (order.shippingInfo!.postalCode.isNotEmpty) Text(order.shippingInfo!.postalCode),
                        if (order.shippingInfo!.instructions.isNotEmpty) Text(order.shippingInfo!.instructions),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Payment Record', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          payment == null
              ? const LoadingWidget(message: 'No payment record yet')
              : Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Provider: ${payment.provider}'),
                        Text('Status: ${payment.status}'),
                        Text('Session: ${payment.checkoutSessionId}'),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
