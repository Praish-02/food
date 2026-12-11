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

  // ─── Restaurants ────────────────────────────────────────────────
  static const String restaurants = '/restaurants/';

  /// Returns the menu URL for a specific restaurant.
  static String restaurantMenu(String restaurantId) =>
      '/restaurants/$restaurantId/menu/';

  // ─── Cart ───────────────────────────────────────────────────────
  static const String cartSync = '/cart/sync/';

  // ─── Orders ─────────────────────────────────────────────────────
  // TODO: Add order endpoints when confirmed by backend engineer.
  // static const String orders = '/orders/';
  // static const String placeOrder = '/orders/place/';

  // ─── FCM ────────────────────────────────────────────────────────
  // TODO: Add FCM token registration endpoint when confirmed.
  // static const String registerFcmToken = '/devices/fcm/';
}
