import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/notifications/application/offers_providers.dart';
import 'package:food/features/notifications/data/offer.dart';
import 'package:food/features/notifications/push_messages.dart';
import 'package:food/main.dart';

import 'fake_push.dart';
import 'fake_server.dart';

/// Phone settings that live in memory instead of in Hive.
class FakePrefs implements AppPrefs {
  FakePrefs({
    this.onboardingSeen = true,
    this.themeMode = ThemeMode.system,
    this.cartJson,
    this.offersEnabled = true,
    this.offersSeenAt,
  });

  @override
  bool onboardingSeen;

  @override
  Future<void> setOnboardingSeen() async => onboardingSeen = true;

  @override
  ThemeMode themeMode;

  @override
  Future<void> setThemeMode(ThemeMode mode) async => themeMode = mode;

  @override
  String? cartJson;

  @override
  Future<void> setCartJson(String json) async => cartJson = json;

  @override
  bool offersEnabled;

  @override
  Future<void> setOffersEnabled(bool on) async => offersEnabled = on;

  @override
  DateTime? offersSeenAt;

  @override
  Future<void> setOffersSeenAt(DateTime time) async => offersSeenAt = time;
}

extension PumpApp on WidgetTester {
  /// Starts the whole app, with [server] in the place of Django, and waits
  /// until the splash screen is gone.
  ///
  /// [offers] are the offers behind the bell on Home. Null = ask [server] for
  /// them, as the app does. Most tests are about something else: then they
  /// get none, and [server] gets only the requests that the test counts.
  Future<void> pumpApp(
    FakeServer server, {
    bool onboardingSeen = true,
    bool loggedIn = false,
    FakePrefs? prefs,
    FakePushMessages? push,
    ThemeMode? brightness,
    Size phoneSize = const Size(412, 915),
    List<Offer>? offers = const [],
  }) async {
    view.physicalSize = phoneSize;
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
    FlutterSecureStorage.setMockInitialValues(
      loggedIn ? {'access_token': 'access', 'refresh_token': 'refresh'} : {},
    );
    if (brightness == ThemeMode.dark) {
      platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(platformDispatcher.clearPlatformBrightnessTestValue);
    }
    await pumpWidget(
      ProviderScope(
        overrides: [
          appPrefsProvider.overrideWithValue(
            prefs ?? FakePrefs(onboardingSeen: onboardingSeen),
          ),
          dioProvider.overrideWithValue(server.dio),
          pushMessagesProvider.overrideWithValue(
            push ?? FakePushMessages(isSetUp: false),
          ),
          if (offers != null) offersProvider.overrideWith((_) async => offers),
        ],
        child: const FoodDashApp(),
      ),
    );
    await pump(const Duration(seconds: 1)); // the splash takes 800 ms
    await runFrames();
  }

  /// Runs a few frames. pumpAndSettle() would wait forever, because the
  /// loading shimmer never stops moving.
  Future<void> runFrames() async {
    for (var i = 0; i < 10; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }

  /// Scrolls to something if needed, then taps it.
  Future<void> scrollAndTap(Finder finder) async {
    await ensureVisible(finder);
    await runFrames();
    await tap(finder);
    await runFrames();
  }

  /// The Android back button.
  Future<void> pressBack() async {
    await binding.handlePopRoute();
    await runFrames();
  }
}
