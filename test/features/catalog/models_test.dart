import 'package:flutter_test/flutter_test.dart';
import 'package:food/features/catalog/data/category.dart';
import 'package:food/features/catalog/data/home_data.dart';
import 'package:food/features/catalog/data/menu_item.dart';
import 'package:food/features/catalog/data/promo_banner.dart';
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

  test('the tag for the photo, or null', () {
    final restaurant = RestaurantSummary.fromJson(
      {...restaurantJson(), 'tag': 'Free delivery'},
    );
    expect(restaurant.tag, 'Free delivery');
    expect(RestaurantSummary.fromJson(restaurantJson()).tag, isNull);

    final dish = MenuItem.fromJson({...menuItemJson(), 'tag': '20% off'});
    expect(dish.tag, '20% off');
    // Kept when the cart is saved on the phone and read again.
    expect(MenuItem.fromJson(dish.toJson()).tag, '20% off');
    expect(MenuItem.fromJson(menuItemJson()).tag, isNull);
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
    // An older server sends no banners at all.
    expect(empty.banners, isEmpty);
  });

  group('PromoBanner', () {
    Json banner({
      String? target = 'category',
      int? restaurant,
      String? category = 'noodles',
    }) =>
        {
          'id': 4,
          'title': '50% off noodles',
          'subtitle': 'Only this weekend',
          'image': 'http://test/media/banners/noodles.jpg',
          'cta_text': 'Order now',
          'target': target,
          'restaurant': restaurant,
          'category': category,
        };

    test('everything filled in', () {
      final parsed = PromoBanner.fromJson(banner());
      expect(parsed.id, 4);
      expect(parsed.title, '50% off noodles');
      expect(parsed.subtitle, 'Only this weekend');
      expect(parsed.image, 'http://test/media/banners/noodles.jpg');
      expect(parsed.ctaText, 'Order now');
      expect(parsed.target, BannerTarget.category);
      expect(parsed.categorySlug, 'noodles');
      expect(parsed.opensSomething, isTrue);
    });

    test('only a title: no picture, no button, opens nothing', () {
      final parsed = PromoBanner.fromJson(
        {'id': 1, 'title': 'Hello', 'image': null, 'target': 'none'},
      );
      expect(parsed.subtitle, '');
      expect(parsed.image, isNull);
      expect(parsed.ctaText, '');
      expect(parsed.opensSomething, isFalse);
    });

    test('a target this app does not know opens nothing', () {
      expect(
        PromoBanner.fromJson(banner(target: 'coupon')).target,
        BannerTarget.none,
      );
      expect(PromoBanner.fromJson(banner(target: null)).target,
          BannerTarget.none);
    });

    test('a restaurant or category target without it opens nothing', () {
      final noRestaurant = PromoBanner.fromJson(banner(target: 'restaurant'));
      expect(noRestaurant.target, BannerTarget.none);
      final noCategory = PromoBanner.fromJson(banner(category: null));
      expect(noCategory.target, BannerTarget.none);

      final restaurant =
          PromoBanner.fromJson(banner(target: 'restaurant', restaurant: 3));
      expect(restaurant.target, BannerTarget.restaurant);
      expect(restaurant.restaurantId, 3);
    });

    test('HomeData keeps the order of the banners', () {
      final home = HomeData.fromJson({
        ...homeJson(),
        'banners': [
          {...banner(), 'id': 2},
          {...banner(), 'id': 1},
        ],
      });
      expect([for (final b in home.banners) b.id], [2, 1]);
    });
  });
}
