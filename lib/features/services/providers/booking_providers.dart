import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/booking_controller.dart';
import '../data/models/booking_model.dart';

class BookingStore extends StateNotifier<List<BookingModel>> {
  BookingStore() : super(const []);

  void addBooking(BookingModel booking) {
    state = [booking, ...state];
  }

  void updateStatus(String bookingId, String status) {
    state = [
      for (final item in state)
        if (item.id == bookingId)
          BookingModel(
            id: item.id,
            userId: item.userId,
            petId: item.petId,
            serviceId: item.serviceId,
            bookingDate: item.bookingDate,
            bookingTime: item.bookingTime,
            status: status,
            notes: item.notes,
            createdAt: item.createdAt,
          )
        else
          item,
    ];
  }
}

final bookingStoreProvider =
    StateNotifierProvider<BookingStore, List<BookingModel>>(
  (ref) => BookingStore(),
);

final userBookingsProvider = Provider<List<BookingModel>>((ref) {
  return ref.watch(bookingStoreProvider);
});

final bookingControllerProvider =
    StateNotifierProvider<BookingController, AsyncValue<void>>(
  (ref) => BookingController(ref),
);