class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.category,
    required this.stock,
    required this.rating,
    required this.isFeatured,
  });

  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final String category;
  final int stock;
  final double rating;
  final bool isFeatured;

  bool get isOutOfStock => stock <= 0;
  String get formattedPrice => '৳${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}';
}
