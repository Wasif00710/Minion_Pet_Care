import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../providers/order_providers.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(userOrdersProvider);

    final children = orders.isEmpty
        ? const <Widget>[
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: 80),
                child: Text('No orders yet'),
              ),
            ),
          ]
        : orders.map<Widget>((order) {
            return Card(
              child: ListTile(
                title: Text('Order #${order.id}'),
                subtitle: Text(
                  '${order.items.length} item(s) • ${order.formattedTotal}\n'
                  '${order.paymentStatus} • ${order.orderStatus}',
                ),
                onTap: () => context.go('/orders/details/${order.id}'),
              ),
            );
          }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: children,
      ),
    );
  }
}