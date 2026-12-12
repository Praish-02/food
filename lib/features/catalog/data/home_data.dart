import 'category.dart';
import 'menu_item.dart';
import 'restaurant.dart';

/// Everything the home screen shows, from one request. Any list can be empty.
class HomeData {
  const HomeData({
    this.categories = const [],
    this.recommended = const [],
    this.popularDishes = const [],
  });

  factory HomeData.fromJson(Map<String, dynamic> json) => HomeData(
        categories: [
          for (final category in json['categories'] as List? ?? const [])
            Category.fromJson(category as Map<String, dynamic>),
        ],
        recommended: [
          for (final restaurant in json['recommended'] as List? ?? const [])
            RestaurantSummary.fromJson(restaurant as Map<String, dynamic>),
        ],
        popularDishes: [
          for (final dish in json['popular_dishes'] as List? ?? const [])
            PopularDish.fromJson(dish as Map<String, dynamic>),
        ],
      );

  final List<Category> categories;
  final List<RestaurantSummary> recommended;
  final List<PopularDish> popularDishes;
}
