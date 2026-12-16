import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Small, non-secret things kept on the phone (Hive), such as whether the
/// onboarding was already shown, and the cart. Tokens do NOT go here: see TokenStorage.
class AppPrefs {
  AppPrefs._(this._box);

  final Box<dynamic> _box;

  static const _onboardingSeenKey = 'onboarding_seen';
  static const _themeModeKey = 'theme_mode';
  static const _cartKey = 'cart';
  static const _offersKey = 'offers';
  static const _offersSeenKey = 'offers_seen_at';

  /// Opens the storage. Called once in main() before the app starts.
  static Future<AppPrefs> open() async {
    await Hive.initFlutter();
    return AppPrefs._(await Hive.openBox<dynamic>('app_prefs'));
  }

  bool get onboardingSeen =>
      _box.get(_onboardingSeenKey, defaultValue: false) as bool;

  Future<void> setOnboardingSeen() => _box.put(_onboardingSeenKey, true);

  /// Saved as 'light' or 'dark'. Nothing saved yet = the same as the phone.
  ThemeMode get themeMode =>
      ThemeMode.values.asNameMap()[_box.get(_themeModeKey)] ?? ThemeMode.system;

  Future<void> setThemeMode(ThemeMode mode) =>
      _box.put(_themeModeKey, mode.name);

  /// The cart as JSON text (see CartController). Null = never saved.
  String? get cartJson => _box.get(_cartKey) as String?;

  Future<void> setCartJson(String json) => _box.put(_cartKey, json);

  /// Offers and festival wishes as notifications. On until the user
  /// switches them off on the profile page.
  bool get offersEnabled => _box.get(_offersKey, defaultValue: true) as bool;

  Future<void> setOffersEnabled(bool on) => _box.put(_offersKey, on);

  /// When the newest offer on the Offers & news page was sent. Older ones
  /// don't light the red dot on the bell. Null = the page was never opened.
  DateTime? get offersSeenAt =>
      DateTime.tryParse(_box.get(_offersSeenKey, defaultValue: '') as String);

  Future<void> setOffersSeenAt(DateTime time) =>
      _box.put(_offersSeenKey, time.toUtc().toIso8601String());
}

/// Set in main() to the opened [AppPrefs].
final appPrefsProvider = Provider<AppPrefs>(
  (ref) => throw UnimplementedError('appPrefsProvider is set in main()'),
);
