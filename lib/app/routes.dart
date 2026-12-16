import '../features/catalog/data/restaurant_query.dart';

/// Every screen's address. Use these instead of typing paths.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String profileSetup = '/profile-setup';

  // The four tabs of the bottom bar.
  static const String home = '/home';
  static const String restaurants = '/restaurants';
  static const String cart = '/cart';
  static const String profile = '/profile';

  /// Pattern for the router. To open a restaurant use [restaurant].
  static const String restaurantPattern = '/restaurant/:id';

  static const String addresses = '/addresses';

  /// For a new address. To change one use [editAddress].
  static const String addressForm = '/addresses/form';

  /// The last step before ordering.
  static const String checkout = '/checkout';
  static const String orders = '/orders';

  /// Pattern for the router. To open an order use [order].
  static const String orderPattern = '/orders/:id';

  // From the profile's More card.
  static const String account = '/account';
  static const String editProfile = '/account/edit';
  static const String deleteAccount = '/account/delete';
  static const String settings = '/settings';
  static const String notificationSettings = '/settings/notifications';
  static const String feedback = '/feedback';
  static const String about = '/about';

  /// The bell on Home.
  static const String offers = '/offers';

  /// Debug builds only.
  static const String devTheme = '/dev/theme';

  /// One restaurant: /restaurant/3
  static String restaurant(int id) => '/restaurant/$id';

  /// The address form, filled in: /addresses/form?id=2
  static String editAddress(int id) => '$addressForm?id=$id';

  /// One order: /orders/12
  static String order(int id) => '/orders/$id';

  /// The same, right after ordering.
  static String orderPlaced(int id) => '${order(id)}?placed=true';

  /// The restaurant list with filters already set, for example
  /// /restaurants?category=noodles&open=true
  static String restaurantsWith(RestaurantQuery query) {
    final parameters = {
      if (query.search.isNotEmpty) 'q': query.search,
      if (query.categorySlug.isNotEmpty) 'category': query.categorySlug,
      if (query.isOpen) 'open': 'true',
      if (query.isPureVeg) 'veg': 'true',
      if (query.isFeatured) 'featured': 'true',
      if (query.ordering != RestaurantOrdering.standard)
        'sort': query.ordering.name,
    };
    if (parameters.isEmpty) return restaurants;
    return Uri(path: restaurants, queryParameters: parameters).toString();
  }

  /// The opposite of [restaurantsWith]: reads the filters from an address.
  /// Anything unknown is ignored.
  static RestaurantQuery restaurantQueryFrom(Uri address) {
    final parameters = address.queryParameters;
    return RestaurantQuery(
      search: parameters['q'] ?? '',
      categorySlug: parameters['category'] ?? '',
      isOpen: parameters['open'] == 'true',
      isPureVeg: parameters['veg'] == 'true',
      isFeatured: parameters['featured'] == 'true',
      ordering: RestaurantOrdering.values.asNameMap()[parameters['sort']] ??
          RestaurantOrdering.standard,
    );
  }

  /// The login screen, which continues to [from] afterwards.
  static String loginThen(String from) =>
      Uri(path: login, queryParameters: {'from': from}).toString();

  /// The same for the profile of a new user.
  static String profileSetupThen(String? from) => from == null
      ? profileSetup
      : Uri(path: profileSetup, queryParameters: {'from': from}).toString();
}
