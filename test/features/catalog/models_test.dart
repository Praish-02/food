import 'package:flutter_test/flutter_test.dart';
import 'package:food/features/catalog/data/category.dart';
import 'package:food/features/catalog/data/home_data.dart';
import 'package:food/features/catalog/data/restaurant.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('Category, with and without an image', () {
    final withImage = Category.fromJson(categoryJson(image: 'http://test/a.png'));
    expect(withImage.name, 'Noodles');
    expect(withImage.slug, 'noodles');
    expect(withImage.image, 'http://test/a.png');
    expect(Category.fromJson(categoryJson()).image, isNull);
  });

  test('RestaurantSummary turns text numbers into doubles', () {
    final restaurant = RestaurantSummary.fromJson(restaurantJson());
    expect(restaurant.id, 3);
    expect(restaurant.name, 'Wok Express');
    expect(restaurant.coverImage, 'http://test/media/restaurants/wok.jpg');
    expect(restaurant.logo, isNull);
    expect(restaurant.categories.single.slug, 'noodles');
    expect(restaurant.rating, 4.5);
    expect(restaurant.ratingCount, 120);
    expect(restaurant.deliveryTimeMin, 20);
    expect(restaurant.deliveryTimeMax, 30);
    expect(restaurant.deliveryFee, 20);
    expect(restaurant.minOrderAmount, 100);
    expect(restaurant.isOpen, isTrue);
    expect(restaurant.isPureVeg, isFalse);
    expect(restaurant.isFeatured, isTrue);
    expect(restaurant.area, 'Obra');
  });

  test('RestaurantSummary without images, categories or valid numbers', () {
    final restaurant = RestaurantSummary.fromJson({
      ...restaurantJson(coverImage: null, categories: []),
      'rating': 'broken',
      'delivery_fee': null,
    });
    expect(restaurant.coverImage, isNull);
    expect(restaurant.categories, isEmpty);
    expect(restaurant.rating, 0);
    expect(restaurant.deliveryFee, 0);
  });

  test('RestaurantDetail has the list fields, the extra fields and the menu', () {
    final detail = RestaurantDetail.fromJson(
      restaurantDetailJson(
        menu: [
          menuItemJson(id: 1, price: '79.50', isVeg: true),
          menuItemJson(id: 2, isAvailable: false),
        ],
      ),
    );
    expect(detail.summary.name, 'Wok Express');
    expect(detail.address, 'Shop 4, Main Market Road');
    expect(detail.latitude, 24.417);
    expect(detail.longitude, 82.98);

    final [first, soldOut] = detail.menu;
    expect(first.price, 79.5);
    expect(first.section, 'Main course');
    expect(first.image, isNull);
    expect(first.isVeg, isTrue);
    expect(first.isBestseller, isTrue);
    expect(first.isAvailable, isTrue);
    expect(soldOut.isAvailable, isFalse); // kept in the list, not dropped
  });

  test('RestaurantDetail without a location or menu', () {
    final detail = RestaurantDetail.fromJson({
      ...restaurantDetailJson(menu: []),
      'latitude': null,
      'longitude': null,
    });
    expect(detail.latitude, isNull);
    expect(detail.longitude, isNull);
    expect(detail.menu, isEmpty);
  });

  test('HomeData, filled and empty', () {
    final home = HomeData.fromJson(homeJson());
    expect(home.categories.single.name, 'Noodles');
    expect(home.recommended.single.name, 'Wok Express');
    expect(home.popularDishes.single.item.name, 'Chilli Chicken Bowl');
    expect(home.popularDishes.single.restaurantId, 3);
    expect(home.popularDishes.single.restaurantName, 'Wok Express');

    final empty = HomeData.fromJson(
      {'categories': <Json>[], 'recommended': <Json>[], 'popular_dishes': <Json>[]},
    );
    expect(empty.categories, isEmpty);
    expect(empty.recommended, isEmpty);
    expect(empty.popularDishes, isEmpty);
  });
}
