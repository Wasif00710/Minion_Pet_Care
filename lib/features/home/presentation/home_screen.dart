import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_spacing.dart';
import '../../auth/providers/auth_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _categories = [
    _HomeCategoryData(
      label: 'Shop',
      subtitle: 'Food & toys',
      route: '/shop',
      imageUrl:
          'https://plus.unsplash.com/premium_photo-1664371206022-59b8607e00ac?auto=format&fit=crop&w=800&q=80',
    ),
    _HomeCategoryData(
      label: 'Trainer',
      subtitle: 'Daily habits',
      route: '/services',
      imageUrl:
          'https://plus.unsplash.com/premium_photo-1679520868103-d5e4ea208f2b?auto=format&fit=crop&w=800&q=80',
    ),
    _HomeCategoryData(
      label: 'Vet',
      subtitle: 'Health care',
      route: '/services',
      imageUrl:
          'https://plus.unsplash.com/premium_photo-1702599034826-083f01bafb22?auto=format&fit=crop&w=1200&q=80',
    ),
    _HomeCategoryData(
      label: 'Boarding',
      subtitle: 'Stay support',
      route: '/services',
      imageUrl:
          'https://images.unsplash.com/photo-1450778869180-41d0601e046e?auto=format&fit=crop&w=800&q=80',
    ),
    _HomeCategoryData(
      label: 'Pet Health',
      subtitle: 'Records & notes',
      route: '/pets',
      imageUrl:
          'https://images.unsplash.com/photo-1511044568932-338cba0ad803?auto=format&fit=crop&w=800&q=80',
    ),
  ];

  static const _featuredPets = [
    _FeaturedPetData(
      title: 'Golden Retriever',
      subtitle: 'Friendly family companion',
      imageUrl:
          'https://images.unsplash.com/photo-1517849845537-4d257902454a?auto=format&fit=crop&w=1200&q=80',
      badge: 'Popular',
      route: '/pets',
    ),
    _FeaturedPetData(
      title: 'Playful Cat Care',
      subtitle: 'Comfort, toys, and wellness tracking',
      imageUrl:
          'https://images.unsplash.com/photo-1708594757650-06fe2df78fb0?auto=format&fit=crop&w=1200&q=80',
      badge: 'Featured',
      route: '/pets',
    ),
    _FeaturedPetData(
      title: 'Vet Consultation',
      subtitle: 'Trusted checkups and health guidance',
      imageUrl:
          'https://images.unsplash.com/photo-1548199973-03cce0bbc87b?auto=format&fit=crop&w=1200&q=80',
      badge: 'Care',
      route: '/services',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider);
    final rawName = user?.fullName.trim() ?? '';
    final displayName =
        rawName.isNotEmpty ? rawName.split(' ').first : 'Pet Parent';

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        20,
        AppSpacing.screenPadding,
        130,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, $displayName 👋',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Welcome back to Minion Pet Care.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Image.asset(
                  AppAssets.logo,
                  width: 32,
                  height: 32,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            readOnly: true,
            onTap: () => context.go('/shop'),
            decoration: const InputDecoration(
              hintText: 'Search products, services, pets...',
              prefixIcon: Icon(Icons.search_rounded),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _BannerHero(
          onPrimaryTap: () => context.go('/pets'),
          onSecondaryTap: () => context.go('/services'),
        ),
        const SizedBox(height: 26),
        _SectionHeader(
          title: 'Categories',
          actionText: 'See all',
          onTap: () => context.go('/services'),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final crossAxisCount = width >= 1100
                ? 5
                : width >= 760
                    ? 3
                    : 2;

            final aspectRatio = width >= 1100
                ? 0.95
                : width >= 760
                    ? 0.92
                    : 0.90;

            return GridView.builder(
              itemCount: _categories.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: aspectRatio,
              ),
              itemBuilder: (context, index) {
                return _CategoryGridCard(data: _categories[index]);
              },
            );
          },
        ),
        const SizedBox(height: 26),
        _SectionHeader(
          title: 'Featured Pets & Care',
          actionText: 'Explore',
          onTap: () => context.go('/pets'),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 270,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _featuredPets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              return _FeaturedPetCard(data: _featuredPets[index]);
            },
          ),
        ),
        const SizedBox(height: 26),
        _SectionHeader(
          title: 'Quick picks',
          actionText: 'Open',
          onTap: () => context.go('/shop'),
        ),
        const SizedBox(height: 14),
        const _QuickPickRow(),
      ],
    );
  }
}

class _BannerHero extends StatelessWidget {
  const _BannerHero({
    required this.onPrimaryTap,
    required this.onSecondaryTap,
  });

  final VoidCallback onPrimaryTap;
  final VoidCallback onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        image: const DecorationImage(
          image: AssetImage(AppAssets.banner),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(
            colors: [
              Colors.black.withOpacity(0.05),
              Colors.black.withOpacity(0.38),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'Minion Pet Care',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Spacer(),
            Text(
              'All-in-one pet care,\nmade warmer and simpler',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    height: 1.08,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Manage pets, shop products, and book trusted services in one friendly place.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withOpacity(0.92),
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onPrimaryTap,
                    child: const Text('Open Pets'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSecondaryTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    child: const Text('Book Care'),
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionText,
    required this.onTap,
  });

  final String title;
  final String actionText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(actionText),
        ),
      ],
    );
  }
}

class _CategoryGridCard extends StatelessWidget {
  const _CategoryGridCard({
    required this.data,
  });

  final _HomeCategoryData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final imageSize = constraints.maxWidth >= 190 ? 108.0 : 94.0;
        final radius = constraints.maxWidth >= 190 ? 28.0 : 24.0;

        return InkWell(
          onTap: () => context.go(data.route),
          borderRadius: BorderRadius.circular(28),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: Image.network(
                    data.imageUrl,
                    width: imageSize,
                    height: imageSize,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: imageSize,
                      height: imageSize,
                      color: AppColors.surfaceSoft,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  data.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        height: 1.2,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FeaturedPetCard extends StatelessWidget {
  const _FeaturedPetCard({
    required this.data,
  });

  final _FeaturedPetData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 235,
      child: InkWell(
        onTap: () => context.go(data.route),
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
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      child: Image.network(
                        data.imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.surfaceSoft,
                          child: const Center(
                            child: Icon(Icons.image_not_supported_outlined),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          data.badge,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data.subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => context.go(data.route),
                        child: const Text('View'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickPickRow extends StatelessWidget {
  const _QuickPickRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickPickCard(
            title: 'Shop essentials',
            subtitle: 'Food, toys, and daily needs',
            icon: Icons.shopping_basket_rounded,
            color: const Color(0xFFFFF1DD),
            onTap: () => context.go('/shop'),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _QuickPickCard(
            title: 'Health records',
            subtitle: 'Notes, vaccines, and care history',
            icon: Icons.favorite_rounded,
            color: const Color(0xFFFFEAF0),
            onTap: () => context.go('/pets'),
          ),
        ),
      ],
    );
  }
}

class _QuickPickCard extends StatelessWidget {
  const _QuickPickCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeCategoryData {
  const _HomeCategoryData({
    required this.label,
    required this.subtitle,
    required this.route,
    required this.imageUrl,
  });

  final String label;
  final String subtitle;
  final String route;
  final String imageUrl;
}

class _FeaturedPetData {
  const _FeaturedPetData({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.badge,
    required this.route,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final String badge;
  final String route;
}