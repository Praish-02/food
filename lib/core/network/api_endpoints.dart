/// API endpoint paths — single source of truth.
/// Combine with [AppConfig.baseUrl] to build full URLs.
/// Do NOT hardcode paths anywhere else.
class ApiEndpoints {
  ApiEndpoints._();

  // ─── Auth ───────────────────────────────────────────────────────
  static const String sendOtp = '/auth/send-otp/';
  static const String verifyOtp = '/auth/verify-otp/';
  static const String refreshToken = '/auth/token/refresh/';
  static const String logout = '/auth/logout/';

  // ─── User ───────────────────────────────────────────────────────
  static const String userMe = '/users/me/';

  // ─── Addresses ──────────────────────────────────────────────────
  static const String addresses = '/addresses/';

  /// One address, to change or delete it.
  static String address(int id) => '/addresses/$id/';

  // ─── Catalog (public: guests may call these) ────────────────────
  static const String home = '/home/';
  static const String categories = '/categories/';
  static const String restaurants = '/restaurants/';

  /// One restaurant. The menu is part of the answer.
  static String restaurant(int id) => '/restaurants/$id/';

  // ─── Cart ───────────────────────────────────────────────────────
  static const String cartSync = '/cart/sync/';

  // ─── Orders ─────────────────────────────────────────────────────
  static const String orders = '/orders/';
  static String order(int id) => '/orders/$id/';
  static String cancelOrder(int id) => '/orders/$id/cancel/';

  // ─── Notifications ──────────────────────────────────────────────
  static const String devices = '/devices/';
  static const String removeDevice = '/devices/remove/';

  /// The latest offers and news, for the bell on Home. Also for guests.
  static const String offers = '/offers/';

  // ─── Feedback ───────────────────────────────────────────────────
  static const String feedback = '/feedback/';
}
