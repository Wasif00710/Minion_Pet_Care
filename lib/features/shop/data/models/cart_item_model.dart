import 'product_model.dart';

class CartItemModel {
  const CartItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.unitPrice,
    required this.quantity,
    required this.stock,
  });

  final String productId;
  final String name;
  final String imageUrl;
  final String category;
  final double unitPrice;
  final int quantity;
  final int stock;

  factory CartItemModel.fromProduct(
    ProductModel product, {
    int quantity = 1,
  }) {
    return CartItemModel(
      productId: product.id,
      name: product.name,
      imageUrl: product.imageUrl,
      category: product.category,
      unitPrice: product.price,
      quantity: quantity,
      stock: product.stock,
    );
  }

  CartItemModel copyWith({
    String? productId,
    String? name,
    String? imageUrl,
    String? category,
    double? unitPrice,
    int? quantity,
    int? stock,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      stock: stock ?? this.stock,
    );
  }

  double get totalPrice => unitPrice * quantity;

  String get formattedUnitPrice {
    final hasFraction = unitPrice % 1 != 0;
    return '৳${unitPrice.toStringAsFixed(hasFraction ? 2 : 0)}';
  }

  String get formattedTotalPrice {
    final total = totalPrice;
    final hasFraction = total % 1 != 0;
    return '৳${total.toStringAsFixed(hasFraction ? 2 : 0)}';
  }
}