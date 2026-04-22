import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../providers/cart_providers.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(cartSummaryProvider);
    final items = summary.items;

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          if (items.isEmpty)
            const Center(child: Padding(
              padding: EdgeInsets.only(top: 80),
              child: Text('Your cart is empty.'),
            ))
          else ...[
            ...items.map((item) => Card(
              child: ListTile(
                title: Text(item.name),
                subtitle: Text('${item.quantity} × ${item.formattedUnitPrice}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => ref.read(cartActionControllerProvider.notifier).updateQuantity(item.productId, item.quantity - 1),
                      icon: const Icon(Icons.remove),
                    ),
                    IconButton(
                      onPressed: () => ref.read(cartActionControllerProvider.notifier).updateQuantity(item.productId, item.quantity + 1),
                      icon: const Icon(Icons.add),
                    ),
                    IconButton(
                      onPressed: () => ref.read(cartActionControllerProvider.notifier).removeItem(item.productId),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            )),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(children: [const Expanded(child: Text('Items')), Text('${summary.totalQuantity}')]),
                    const SizedBox(height: 8),
                    Row(children: [const Expanded(child: Text('Subtotal')), Text(summary.formattedSubtotal)]),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => context.go('/shop/checkout'),
                        child: const Text('Proceed to Checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
