import 'featured_item_model.dart';
import 'home_banner_model.dart';
import 'home_category_model.dart';

class HomeContentState {
  const HomeContentState({
    required this.banner,
    required this.categories,
    required this.featured,
  });

  final HomeBannerModel banner;
  final List<HomeCategoryModel> categories;
  final List<FeaturedItemModel> featured;
}
