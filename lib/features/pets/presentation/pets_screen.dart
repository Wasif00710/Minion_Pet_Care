import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../data/models/pet_model.dart';
import '../providers/pets_providers.dart';

class PetsScreen extends ConsumerWidget {
  const PetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pets = ref.watch(userPetsProvider).maybeWhen(
          data: (items) => items,
          orElse: () => const <PetModel>[],
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gridCount = width >= 1120
            ? 3
            : width >= 760
                ? 2
                : 1;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            20,
            AppSpacing.screenPadding,
            130,
          ),
          children: [
            _PetsHeader(
              onAddTap: () => context.push('/pets/add'),
              pets: pets,
            ),
            const SizedBox(height: 20),
            _PetsHero(
              onTap: () => context.push('/pets/add'),
            ),
            const SizedBox(height: 24),
            if (pets.isEmpty)
              _EmptyPetsState(
                onTap: () => context.push('/pets/add'),
              )
            else
              GridView.builder(
                itemCount: pets.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: gridCount,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: width >= 760 ? 0.96 : 0.84,
                ),
                itemBuilder: (context, index) {
                  return _PetCard(pet: pets[index]);
                },
              ),
          ],
        );
      },
    );
  }
}

class _PetsHeader extends StatelessWidget {
  const _PetsHeader({
    required this.onAddTap,
    required this.pets,
  });

  final VoidCallback onAddTap;
  final List<PetModel> pets;

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 560;

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Pets',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            pets.isEmpty
                ? 'Create beautiful pet profiles and keep all care details together.'
                : 'Manage profiles, health records, and daily care in one beautiful place.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onAddTap,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 54),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Pet'),
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Pets',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                pets.isEmpty
                    ? 'Create beautiful pet profiles and keep all care details together.'
                    : 'Manage profiles, health records, and daily care in one beautiful place.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 150,
          child: ElevatedButton.icon(
            onPressed: onAddTap,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 54),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Pet'),
          ),
        ),
      ],
    );
  }
}

class _PetsHero extends StatelessWidget {
  const _PetsHero({
    required this.onTap,
  });

  final VoidCallback onTap;

  static const _dogImage =
      'https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&w=1200&q=80';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 430;
        final heroHeight = isNarrow ? 260.0 : 235.0;
        final imageWidth = isNarrow ? 140.0 : 170.0;
        final textWidth = isNarrow ? 150.0 : 220.0;

        return Container(
          height: heroHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFF0D9),
                Color(0xFFFFE5C0),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pet profiles that feel alive',
                        maxLines: isNarrow ? 3 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontSize: isNarrow ? 22 : null,
                              height: 1.08,
                            ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: textWidth,
                        child: Text(
                          'Add photos, breed details, and track each companion with a warmer, cleaner layout.',
                          maxLines: isNarrow ? 4 : 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppColors.textPrimary,
                              ),
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: isNarrow ? 160 : 170,
                        child: ElevatedButton(
                          onPressed: onTap,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 54),
                          ),
                          child: const Text('Create New Pet'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(30),
                ),
                child: SizedBox(
                  width: imageWidth,
                  height: double.infinity,
                  child: Image.network(
                    _dogImage,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.surfaceSoft,
                      child: const Center(
                        child: Icon(
                          Icons.pets_rounded,
                          size: 44,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({
    required this.pet,
  });

  final PetModel pet;

  @override
  Widget build(BuildContext context) {
    final imageUrl = pet.imageUrl.trim().isNotEmpty
        ? pet.imageUrl.trim()
        : _fallbackImageForType(pet.type);

    return InkWell(
      onTap: () => context.push('/pets/details/${pet.id}'),
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surfaceSoft,
                    child: const Center(
                      child: Icon(
                        Icons.pets_rounded,
                        size: 42,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pet.subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MetaChip(label: '${pet.age} yrs'),
                      _MetaChip(label: pet.gender),
                      _MetaChip(label: pet.formattedWeight),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/pets/edit/${pet.id}'),
                          child: const Text('Edit'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => context.push('/pets/details/${pet.id}'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 54),
                          ),
                          child: const Text('Details'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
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
          fontSize: 12.5,
        ),
      ),
    );
  }
}

class _EmptyPetsState extends StatelessWidget {
  const _EmptyPetsState({
    required this.onTap,
  });

  final VoidCallback onTap;

  static const _dogImage =
      'https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&w=1200&q=80';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: Image.network(
                _dogImage,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.surfaceSoft,
                  child: const Center(
                    child: Icon(
                      Icons.pets_rounded,
                      size: 48,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'No pets added yet',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first pet profile to unlock health records, service bookings, and a more personal care experience.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 220,
            child: ElevatedButton.icon(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 54),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create First Pet'),
            ),
          ),
        ],
      ),
    );
  }
}