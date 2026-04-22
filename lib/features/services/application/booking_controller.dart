import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/models/booking_model.dart';
import '../providers/booking_providers.dart';

class BookingController extends StateNotifier<AsyncValue<void>> {
  BookingController(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  void reset() {
    state = const AsyncData(null);
  }

  Future<String?> createBooking({
    required String petId,
    required String serviceId,
    required DateTime bookingDate,
    required String bookingTime,
    required String notes,
  }) async {
    final user = _ref.read(authUserProvider);
    if (user == null) return null;

    state = const AsyncLoading();

    try {
      final booking = BookingModel(
        id: 'booking_${DateTime.now().millisecondsSinceEpoch}',
        userId: user.uid,
        petId: petId,
        serviceId: serviceId,
        bookingDate: bookingDate,
        bookingTime: bookingTime,
        status: 'pending',
        notes: notes,
        createdAt: DateTime.now(),
      );

      _ref.read(bookingStoreProvider.notifier).addBooking(booking);
      state = const AsyncData(null);
      return booking.id;
    } catch (error, stack) {
      state = AsyncError(error, stack);
      return null;
    }
  }
}