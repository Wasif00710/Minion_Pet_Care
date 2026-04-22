import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../providers/pet_health_providers.dart';
import '../providers/pets_providers.dart';

class VaccinationHistoryScreen extends ConsumerWidget {
  const VaccinationHistoryScreen({
    super.key,
    required this.petId,
  });

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(petDetailsProvider(petId));
    final items = ref.watch(petVaccinationsProvider(petId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              context.pop();
            } else {
              context.go('/pets/details/$petId');
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Vaccination History'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          18,
          AppSpacing.screenPadding,
          32,
        ),
        children: [
          if (pet != null)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${pet.type} • ${pet.breed}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          if (pet != null) const SizedBox(height: 16),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.vaccines_rounded,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'No vaccinations yet',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...items.map(
              (item) => Card(
                child: ListTile(
                  title: Text(item.vaccineName),
                  subtitle: Text(
                    'Date: ${item.formatDate(item.date)}\nNext Due: ${item.formatDate(item.nextDueDate)}'
                    '${item.providerName.isNotEmpty ? '\nProvider: ${item.providerName}' : ''}'
                    '${item.notes.isNotEmpty ? '\nNotes: ${item.notes}' : ''}',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}