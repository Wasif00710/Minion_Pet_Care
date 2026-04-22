class BookingModel {
  const BookingModel({
    required this.id,
    required this.userId,
    required this.petId,
    required this.serviceId,
    required this.bookingDate,
    required this.bookingTime,
    required this.status,
    required this.notes,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String petId;
  final String serviceId;
  final DateTime bookingDate;
  final String bookingTime;
  final String status;
  final String notes;
  final DateTime createdAt;

  String get formattedDate => '${bookingDate.day.toString().padLeft(2, '0')}/${bookingDate.month.toString().padLeft(2, '0')}/${bookingDate.year}';
}
