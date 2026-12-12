import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_repository.dart';
import '../data/category.dart';
import '../data/home_data.dart';
import '../data/restaurant.dart';

/// The home screen's data. Loaded once and then remembered.
/// To load it again: `ref.invalidate(homeProvider)`.
final homeProvider = FutureProvider<HomeData>((ref) {
  return ref.watch(catalogRepositoryProvider).getHome();
});

/// All categories. Used to find the name that belongs to a slug.
final categoriesProvider = FutureProvider<List<Category>>((ref) {
  return ref.watch(catalogRepositoryProvider).getCategories();
});

/// One restaurant with its menu: `ref.watch(restaurantDetailProvider(3))`.
/// autoDispose: forgotten when the screen closes, so opening it again shows
/// the current menu and not an old one.
final restaurantDetailProvider =
    FutureProvider.autoDispose.family<RestaurantDetail, int>((ref, id) {
  return ref.watch(catalogRepositoryProvider).getRestaurant(id);
});
