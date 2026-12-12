import 'package:flutter_test/flutter_test.dart';
import 'package:food/app/routes.dart';
import 'package:food/features/catalog/data/restaurant_query.dart';

void main() {
  RestaurantQuery read(String address) =>
      AppRoutes.restaurantQueryFrom(Uri.parse(address));

  test('no filters is the plain address', () {
    expect(AppRoutes.restaurantsWith(const RestaurantQuery()), '/restaurants');
    expect(read('/restaurants'), const RestaurantQuery());
  });

  test('every filter survives the trip through the address', () {
    const query = RestaurantQuery(
      search: 'fish & chips 50% ₹?',
      categorySlug: 'street-food',
      isOpen: true,
      isPureVeg: true,
      isFeatured: true,
      ordering: RestaurantOrdering.deliveryFee,
    );
    expect(read(AppRoutes.restaurantsWith(query)), query);
  });

  test('the address from the plan works', () {
    expect(
      read('/restaurants?category=noodles&q=wok'),
      const RestaurantQuery(categorySlug: 'noodles', search: 'wok'),
    );
  });

  test('unknown values are ignored', () {
    expect(
      read('/restaurants?sort=banana&open=maybe&hello=1'),
      const RestaurantQuery(),
    );
  });
}
