class PaymentRecordModel {
  const PaymentRecordModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.provider,
    required this.status,
    required this.checkoutUrl,
    required this.checkoutSessionId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String orderId;
  final String userId;
  final String provider;
  final String status;
  final String checkoutUrl;
  final String checkoutSessionId;
  final DateTime createdAt;
  final DateTime updatedAt;
}
