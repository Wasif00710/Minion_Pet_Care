import '../models/featured_item_model.dart';
import '../models/home_banner_model.dart';
import '../models/home_category_model.dart';
import '../models/home_content_state.dart';

HomeContentState getHomeDummyData() {
  return const HomeContentState(
    banner: HomeBannerModel(
      title: 'Everything your pet needs',
      subtitle: 'Shop products, book services, and manage health in one place.',
      imageUrl: '',
    ),
    categories: [
      HomeCategoryModel(label: 'Shop', iconName: 'shop'),
      HomeCategoryModel(label: 'Trainer', iconName: 'trainer'),
      HomeCategoryModel(label: 'Vet', iconName: 'vet'),
      HomeCategoryModel(label: 'Boarding', iconName: 'boarding'),
      HomeCategoryModel(label: 'Pet Health', iconName: 'health'),
    ],
    featured: [
      FeaturedItemModel(
        title: 'Premium Dog Food',
        subtitle: 'Healthy daily nutrition for active pets.',
        tag: 'Shop',
      ),
      FeaturedItemModel(
        title: 'Vet Consultation',
        subtitle: 'Book a trusted vet visit in minutes.',
        tag: 'Service',
      ),
      FeaturedItemModel(
        title: 'Pet Profile',
        subtitle: 'Keep vaccinations and records together.',
        tag: 'Health',
      ),
    ],
  );
}
