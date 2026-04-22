import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../providers/booking_providers.dart';

class BookingHistoryScreen extends ConsumerWidget {
  const BookingHistoryScreen({super.key});

  void _goBack(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      context.pop();
    } else {
      context.go('/services');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(userBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => _goBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Booking History'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: bookings.isEmpty
            ? const [
                Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Text('No bookings yet'),
                  ),
                ),
              ]
            : bookings
                .map(
                  (item) => Card(
                    child: ListTile(
                      title: Text(item.serviceId),
                      subtitle: Text(
                        '${item.formattedDate} • ${item.bookingTime} • ${item.status}',
                      ),
                    ),
                  ),
                )
                .toList(),
      ),
    );
  }
}