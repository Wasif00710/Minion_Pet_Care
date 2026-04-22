import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../providers/services_providers.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          20,
          AppSpacing.screenPadding,
          0,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Services',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/services/history'),
                  child: const Text('History'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const TabBar(
              tabs: [
                Tab(text: 'Trainer'),
                Tab(text: 'Vet'),
                Tab(text: 'Boarding'),
              ],
            ),
            const SizedBox(height: 12),
            const Expanded(
              child: TabBarView(
                children: [
                  _ServicesList(type: 'trainer'),
                  _ServicesList(type: 'vet'),
                  _ServicesList(type: 'boarding'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicesList extends ConsumerWidget {
  const _ServicesList({required this.type});

  final String type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesByTypeProvider(type));

    if (services.isEmpty) {
      return const Center(
        child: Text('No services yet'),
      );
    }

    return ListView.separated(
      itemCount: services.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final service = services[index];

        return Card(
          child: ListTile(
            title: Text(service.title),
            subtitle: Text(
              '${service.formattedPrice} • ${service.duration} • ${service.location}',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/services/details/${service.id}'),
          ),
        );
      },
    );
  }
}