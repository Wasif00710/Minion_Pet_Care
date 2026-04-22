import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/user_profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider);
    final profile = ref.watch(currentUserProfileProvider).maybeWhen(
          data: (value) => value,
          orElse: () => null,
        );

    if (user == null) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text(
            'Profile',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          const Text('You are not signed in.'),
        ],
      );
    }

    final displayName = (profile?.displayName.trim().isNotEmpty ?? false)
        ? profile!.displayName.trim()
        : (user.fullName.trim().isNotEmpty ? user.fullName.trim() : user.email);

    final email =
        (profile?.email.trim().isNotEmpty ?? false) ? profile!.email.trim() : user.email;

    final phone =
        (profile?.phone.trim().isNotEmpty ?? false) ? profile!.phone.trim() : 'No phone added yet';

    final role =
        (profile?.role.trim().isNotEmpty ?? false) ? profile!.role.trim() : 'user';

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        20,
        AppSpacing.screenPadding,
        120,
      ),
      children: [
        Text(
          'Profile',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(email),
                Text(phone),
                Text('Role: $role'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Orders'),
                subtitle: const Text('Order history and payment returns'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go('/orders/history'),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.settings_outlined),
                title: Text('Settings'),
                subtitle: Text('General app settings placeholder'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          label: 'Sign Out',
          variant: AppButtonVariant.secondary,
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).signOut();
            if (context.mounted) {
              context.go('/login');
            }
          },
        ),
      ],
    );
  }
}