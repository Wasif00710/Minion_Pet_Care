import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../providers/services_providers.dart';

class ServiceDetailsScreen extends ConsumerWidget {
  const ServiceDetailsScreen({
    super.key,
    required this.serviceId,
  });

  final String serviceId;

  void _goBack(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      context.pop();
    } else {
      context.go('/services');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(serviceDetailsProvider(serviceId));

    if (service == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => _goBack(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Service Details'),
        ),
        body: const Center(
          child: Text('Service not found'),
        ),
      );
    }

    final providerAsync = ref.watch(providerDetailsProvider(service.providerId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => _goBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Service Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(service.description),
                  const SizedBox(height: 12),
                  Text('${service.formattedPrice} • ${service.duration}'),
                  Text('Location: ${service.location}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          providerAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(error.toString()),
              ),
            ),
            data: (provider) => Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: provider == null
                    ? const Text('Provider not found')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(provider.roleTitle),
                          const SizedBox(height: 8),
                          Text(provider.about),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () => context.push('/services/book/$serviceId'),
            child: const Text('Book Now'),
          ),
        ],
      ),
    );
  }
}