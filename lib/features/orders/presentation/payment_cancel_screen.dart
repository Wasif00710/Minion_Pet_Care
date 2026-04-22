import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../data/repositories/order_repository.dart';

class PaymentCancelScreen extends ConsumerStatefulWidget {
  const PaymentCancelScreen({super.key, required this.orderId});
  final String orderId;

  @override
  ConsumerState<PaymentCancelScreen> createState() => _PaymentCancelScreenState();
}

class _PaymentCancelScreenState extends ConsumerState<PaymentCancelScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.orderId.isNotEmpty) {
        ref.read(orderRepositoryProvider).markCancelled(widget.orderId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Cancelled')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.close_rounded, size: 60, color: Colors.redAccent),
                  const SizedBox(height: 16),
                  Text('Payment was cancelled', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Order ID: ${widget.orderId}'),
                  const SizedBox(height: 16),
                  AppButton(label: 'Back to Cart', onPressed: () => context.go('/shop/cart')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
