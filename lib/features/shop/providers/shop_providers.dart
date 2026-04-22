import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/product_model.dart';
import '../data/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(),
);

final productsStreamProvider = StreamProvider<List<ProductModel>>((ref) {
  return ref.watch(productRepositoryProvider).watchProducts();
});

final productCategoryFilterProvider = StateProvider<String>((ref) => 'All');
final productSearchQueryProvider = StateProvider<String>((ref) => '');

final productCategoriesProvider = Provider<List<String>>((ref) {
  final products = ref.watch(productsStreamProvider).maybeWhen(
        data: (items) => items,
        orElse: () => const <ProductModel>[],
      );

  final categories = products.map((e) => e.category).toSet().toList()..sort();
  return ['All', ...categories];
});

final filteredProductsProvider = Provider<List<ProductModel>>((ref) {
  final products = ref.watch(productsStreamProvider).maybeWhen(
        data: (items) => items,
        orElse: () => const <ProductModel>[],
      );

  final category = ref.watch(productCategoryFilterProvider);
  final query = ref.watch(productSearchQueryProvider).trim().toLowerCase();

  return products.where((product) {
    final matchesCategory = category == 'All' || product.category == category;
    final matchesSearch = query.isEmpty ||
        product.name.toLowerCase().contains(query) ||
        product.description.toLowerCase().contains(query) ||
        product.category.toLowerCase().contains(query);

    return matchesCategory && matchesSearch;
  }).toList();
});

final productDetailsProvider = Provider.family<ProductModel?, String>(
  (ref, productId) {
    final products = ref.watch(productsStreamProvider).maybeWhen(
          data: (items) => items,
          orElse: () => const <ProductModel>[],
        );

    for (final item in products) {
      if (item.id == productId) return item;
    }

    return null;
  },
);