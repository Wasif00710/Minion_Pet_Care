import '../../../shop/data/models/cart_item_model.dart';

class OrderItemModel {
  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.unitPrice,
    required this.quantity,
    required this.totalPrice,
  });

  final String id;
  final String orderId;
  final String productId;
  final String name;
  final String imageUrl;
  final String category;
  final double unitPrice;
  final int quantity;
  final double totalPrice;

  String get formattedUnitPrice => '৳${unitPrice.toStringAsFixed(unitPrice % 1 == 0 ? 0 : 2)}';
  String get formattedTotalPrice => '৳${totalPrice.toStringAsFixed(totalPrice % 1 == 0 ? 0 : 2)}';

  Map<String, dynamic> toMap() => {
        'id': id,
        'orderId': orderId,
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'category': category,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'totalPrice': totalPrice,
      };

  Map<String, dynamic> toEmbeddedMap() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'category': category,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'totalPrice': totalPrice,
      };

  factory OrderItemModel.fromCartItem(CartItemModel item, {required String orderId}) {
    return OrderItemModel(
      id: '${orderId}_${item.productId}',
      orderId: orderId,
      productId: item.productId,
      name: item.name,
      imageUrl: item.imageUrl,
      category: item.category,
      unitPrice: item.unitPrice,
      quantity: item.quantity,
      totalPrice: item.totalPrice,
    );
  }
}
