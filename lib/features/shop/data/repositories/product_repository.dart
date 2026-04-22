import '../models/product_model.dart';

class ProductRepository {
  Stream<List<ProductModel>> watchProducts() async* {
    yield const [
      ProductModel(
        id: 'prod_dry_food_1',
        name: 'Premium Adult Dog Food',
        description: 'Balanced nutrition for daily feeding.',
        imageUrl: 'https://image.chewy.com/catalog/general/images/moe/068c1929-eb2d-7c26-8000-529daa06e7e7._AC_SL248_V1_.jpg',
        price: 1250,
        category: 'Food',
        stock: 18,
        rating: 4.7,
        isFeatured: true,
      ),
      ProductModel(
        id: 'prod_bowl_1',
        name: 'Ceramic Pet Bowl',
        description: 'Easy-to-clean bowl for food or water.',
        imageUrl: 'https://image.chewy.com/catalog/general/images/petrageous-designs-metro-deep-ceramic-dog-cat-bowl-4-cup/img-651588._AC_SL248_V1_.jpg',
        price: 480,
        category: 'Accessories',
        stock: 25,
        rating: 4.4,
        isFeatured: false,
      ),
      ProductModel(
        id: 'prod_toy_1',
        name: 'Interactive Rope Toy',
        description: 'Soft chewing and play rope for active pets.',
        imageUrl: 'https://image.chewy.com/catalog/general/images/moe/06835cf9-539c-70db-8000-a6b9695b9153._AC_SL248_V1_.jpg',
        price: 320,
        category: 'Toys',
        stock: 12,
        rating: 4.6,
        isFeatured: true,
      ),
    ];
  }
}
