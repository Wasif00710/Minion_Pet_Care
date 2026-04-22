import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../data/repositories/order_repository.dart';
import '../providers/order_providers.dart';

class PaymentSuccessScreen extends ConsumerStatefulWidget {
  const PaymentSuccessScreen({super.key, required this.orderId, required this.checkoutSessionId});
  final String orderId;
  final String checkoutSessionId;

  @override
  ConsumerState<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends ConsumerState<PaymentSuccessScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.orderId.isNotEmpty) {
        ref.read(orderRepositoryProvider).markPaid(widget.orderId, widget.checkoutSessionId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.orderId.isEmpty ? null : ref.watch(orderDetailsProvider(widget.orderId));
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Success')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.check_circle_rounded, size: 60, color: Colors.green),
                  const SizedBox(height: 16),
                  Text('Stripe returned successfully', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Order ID: ${widget.orderId}'),
                  Text('Session: ${widget.checkoutSessionId}'),
                  if (order != null) ...[
                    const SizedBox(height: 8),
                    Text('Payment Status: ${order.paymentStatus}'),
                    Text('Order Status: ${order.orderStatus}'),
                  ],
                  const SizedBox(height: 16),
                  AppButton(label: 'Open Order Details', onPressed: () => context.go('/orders/details/${widget.orderId}')),
                  const SizedBox(height: 12),
                  AppButton(label: 'View Order History', variant: AppButtonVariant.secondary, onPressed: () => context.go('/orders/history')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
