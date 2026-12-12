import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Small, non-secret settings kept on the phone (Hive), such as whether the
/// onboarding was already shown. Tokens do NOT go here: see TokenStorage.
class AppPrefs {
  AppPrefs._(this._box);

  final Box<dynamic> _box;

  static const _onboardingSeenKey = 'onboarding_seen';
  static const _themeModeKey = 'theme_mode';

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
}

/// Set in main() to the opened [AppPrefs].
final appPrefsProvider = Provider<AppPrefs>(
  (ref) => throw UnimplementedError('appPrefsProvider is set in main()'),
);
