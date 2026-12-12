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

  /// Debug builds only.
  static const String devTheme = '/dev/theme';

  /// One restaurant: /restaurant/3
  static String restaurant(int id) => '/restaurant/$id';

  /// The restaurant list with filters already set, for example
  /// /restaurants?category=noodles
  static String restaurantsWith({
    String? categorySlug,
    String? search,
    bool isFeatured = false,
  }) {
    final parameters = {
      'category': ?categorySlug,
      'q': ?search,
      if (isFeatured) 'featured': 'true',
    };
    return Uri(path: restaurants, queryParameters: parameters).toString();
  }

  /// The login screen, which continues to [from] afterwards.
  static String loginThen(String from) =>
      Uri(path: login, queryParameters: {'from': from}).toString();
}
