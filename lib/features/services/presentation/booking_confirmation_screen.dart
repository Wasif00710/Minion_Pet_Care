import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';

class BookingConfirmationPayload {
  const BookingConfirmationPayload({
    this.bookingId = '',
    this.serviceTitle = 'Service Booking',
    this.bookingDateText = '',
    this.bookingTime = '',
    this.status = 'pending',
  });

  final String bookingId;
  final String serviceTitle;
  final String bookingDateText;
  final String bookingTime;
  final String status;
}

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({
    super.key,
    required this.payload,
  });

  final BookingConfirmationPayload payload;

  void _goBack(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      context.pop();
    } else {
      context.go('/services/history');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => _goBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Booking Confirmed'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 60,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    payload.serviceTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text('Booking ID: ${payload.bookingId}'),
                  Text('Date: ${payload.bookingDateText}'),
                  Text('Time: ${payload.bookingTime}'),
                  Text('Status: ${payload.status}'),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'View Booking History',
                    onPressed: () => context.go('/services/history'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}