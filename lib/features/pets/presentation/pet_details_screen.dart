import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../providers/pet_health_providers.dart';
import '../providers/pets_providers.dart';

class PetDetailsScreen extends ConsumerWidget {
  const PetDetailsScreen({
    super.key,
    required this.petId,
  });

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(petDetailsProvider(petId));

    if (pet == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                context.pop();
              } else {
                context.go('/pets');
              }
            },
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Pet Details'),
        ),
        body: const Center(
          child: Text('Pet not found'),
        ),
      );
    }

    final records = ref.watch(petHealthRecordsProvider(petId));
    final vaccinations = ref.watch(petVaccinationsProvider(petId));
    final bookings = ref.watch(petBookingsProvider(petId));

    final imageUrl = pet.imageUrl.trim().isNotEmpty
        ? pet.imageUrl.trim()
        : _fallbackImageForType(pet.type);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              context.pop();
            } else {
              context.go('/pets');
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Pet Details'),
        actions: [
          IconButton(
            onPressed: () => context.push('/pets/edit/${pet.id}'),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          18,
          AppSpacing.screenPadding,
          32,
        ),
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  child: SizedBox(
                    height: 230,
                    width: double.infinity,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surfaceSoft,
                        child: const Center(
                          child: Icon(
                            Icons.pets_rounded,
                            size: 52,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        pet.subtitle,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _MetaChip(label: '${pet.age} years'),
                          _MetaChip(label: pet.gender),
                          _MetaChip(label: pet.formattedWeight),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => context.push('/pets/health/${pet.id}'),
                  child: const Text('Health Records'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push('/pets/vaccinations/${pet.id}'),
                  child: const Text('Vaccinations'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Medical note section',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (records.isEmpty)
            const _InfoCard(
              text: 'No health records yet',
            )
          else
            ...records.take(2).map(
                  (record) => Card(
                    child: ListTile(
                      title: Text(record.title),
                      subtitle: Text(
                        '${record.recordType} • ${record.formattedDate}\n${record.description}',
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 18),
          Text(
            'Linked bookings',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (bookings.isEmpty)
            const _InfoCard(
              text: 'No bookings linked yet',
            )
          else
            ...bookings.map(
                  (booking) => Card(
                    child: ListTile(
                      title: Text(booking.serviceId),
                      subtitle: Text(
                        '${booking.formattedDate} • ${booking.bookingTime} • ${booking.status}',
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 18),
          Text(
            'Vaccination history',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (vaccinations.isEmpty)
            const _InfoCard(
              text: 'No vaccinations yet',
            )
          else
            ...vaccinations.take(2).map(
                  (item) => Card(
                    child: ListTile(
                      title: Text(item.vaccineName),
                      subtitle: Text(
                        'Date: ${item.formatDate(item.date)}\nNext Due: ${item.formatDate(item.nextDueDate)}',
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  static String _fallbackImageForType(String type) {
    switch (type.toLowerCase()) {
      case 'cat':
        return 'https://images.unsplash.com/photo-1511044568932-338cba0ad803?auto=format&fit=crop&w=1200&q=80';
      case 'bird':
        return 'https://images.unsplash.com/photo-1444464666168-49d633b86797?auto=format&fit=crop&w=1200&q=80';
      default:
        return 'https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&w=1200&q=80';
    }
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}