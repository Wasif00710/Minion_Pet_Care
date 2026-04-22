import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../data/models/product_model.dart';
import '../providers/cart_providers.dart';
import '../providers/shop_providers.dart';

class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(filteredProductsProvider);
    final categories = ref.watch(productCategoriesProvider);
    final selectedCategory = ref.watch(productCategoryFilterProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        20,
        AppSpacing.screenPadding,
        120,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Shop', style: Theme.of(context).textTheme.headlineMedium),
            ),
            IconButton(
              onPressed: () => context.go('/shop/cart'),
              icon: Badge.count(count: cartCount, child: const Icon(Icons.shopping_cart_outlined)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Browse products and add items to your cart.', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 16),
        TextField(
          onChanged: (value) => ref.read(productSearchQueryProvider.notifier).state = value,
          decoration: const InputDecoration(
            hintText: 'Search pet food, bowls, toys...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final category = categories[index];
              return ChoiceChip(
                label: Text(category),
                selected: category == selectedCategory,
                onSelected: (_) => ref.read(productCategoryFilterProvider.notifier).state = category,
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemCount: categories.length,
          ),
        ),
        const SizedBox(height: 18),
        if (products.isEmpty)
          const Center(child: Text('No products found.'))
        else
          GridView.builder(
            itemCount: products.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 900 ? 3 : 1,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: MediaQuery.of(context).size.width > 900 ? 0.9 : 1.2,
            ),
            itemBuilder: (context, index) => _ProductCard(product: products[index]),
          ),
      ],
    );
  }
}

class _ProductCard extends ConsumerWidget {
  const _ProductCard({required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.pets_rounded, size: 48, color: AppColors.primaryDeep),
              ),
            ),
            const SizedBox(height: 12),
            Text(product.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(product.description, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(product.formattedPrice, style: Theme.of(context).textTheme.titleMedium)),
                Text(product.category),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/shop/product/${product.id}'),
                    child: const Text('Details'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => ref.read(cartActionControllerProvider.notifier).addProduct(product),
                    child: const Text('Add'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
