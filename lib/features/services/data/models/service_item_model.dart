class ServiceItemModel {
  const ServiceItemModel({
    required this.id,
    required this.title,
    required this.type,
    required this.providerId,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.duration,
    required this.rating,
    required this.location,
    required this.availability,
  });

  final String id;
  final String title;
  final String type;
  final String providerId;
  final String description;
  final String imageUrl;
  final double price;
  final String duration;
  final double rating;
  final String location;
  final List<String> availability;

  String get formattedPrice => '৳${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}';
  String get normalizedType => type.toLowerCase();
}
