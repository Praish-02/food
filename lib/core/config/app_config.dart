/// App-level configuration constants.
/// Base URL and environment settings live here ONLY.
class AppConfig {
  AppConfig._();

  /// API base URL — change per environment.
  /// TODO: Replace with your actual Django server URL.
  static const String baseUrl = 'http://172.16.224.206:8000/api/v1';


  /// Request timeout in milliseconds.
  static const int connectTimeout = 15000;
  static const int receiveTimeout = 15000;

  /// Restaurants per page in the list (Django allows up to 50).
  /// To try the infinite scroll with little data, start the app with:
  ///   flutter run --dart-define=PAGE_SIZE=3
  static const int restaurantsPerPage =
      int.fromEnvironment('PAGE_SIZE', defaultValue: 10);

  /// Google Maps API key — loaded from build config, never hardcoded.
  /// TODO: Inject via --dart-define or env variable at build time.
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  /// App metadata
  static const String appName = 'FoodDash';
  static const String appTagline = 'Delicious food, delivered fast';
  static const String appVersion = '1.0.0';

  /// Phone number config
  static const String countryCode = '+91';
  static const int phoneNumberLength = 10;
  static const int otpLength = 6;
  static const int otpResendSeconds = 30;

  /// Delivery fee and tax for display (server recalculates)
  static const double displayDeliveryFee = 40.0;
  static const double displayTaxPercent = 5.0;
}
