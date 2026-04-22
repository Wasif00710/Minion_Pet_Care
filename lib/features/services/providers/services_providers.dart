import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/service_item_model.dart';
import '../data/models/service_provider_model.dart';
import '../data/repositories/services_repository.dart';

final servicesRepositoryProvider = Provider<ServicesRepository>(
  (ref) => ServicesRepository(),
);

final servicesStreamProvider = StreamProvider<List<ServiceItemModel>>((ref) {
  return ref.watch(servicesRepositoryProvider).watchServices();
});

final servicesByTypeProvider =
    Provider.family<List<ServiceItemModel>, String>((ref, type) {
  final services = ref.watch(servicesStreamProvider).maybeWhen(
        data: (items) => items,
        orElse: () => const <ServiceItemModel>[],
      );

  return services
      .where((service) => service.normalizedType == type.toLowerCase())
      .toList();
});

final serviceDetailsProvider =
    Provider.family<ServiceItemModel?, String>((ref, serviceId) {
  final services = ref.watch(servicesStreamProvider).maybeWhen(
        data: (items) => items,
        orElse: () => const <ServiceItemModel>[],
      );

  for (final item in services) {
    if (item.id == serviceId) return item;
  }

  return null;
});

final providerDetailsProvider =
    StreamProvider.family<ServiceProviderModel?, String>((ref, providerId) {
  return ref.watch(servicesRepositoryProvider).watchProvider(providerId);
});