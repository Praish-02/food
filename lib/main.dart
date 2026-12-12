import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'core/core.dart';
import 'features/notifications/push_listener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await AppPrefs.open();

  runApp(
    // ProviderScope makes Riverpod providers (Dio, token storage, router, ...)
    // available to every screen.
    ProviderScope(
      overrides: [appPrefsProvider.overrideWithValue(prefs)],
      child: const FoodDashApp(),
    ),
  );
}

/// Root widget. Which screen is shown is decided by the router
/// (see app/router.dart), based on the login state.
class FoodDashApp extends ConsumerWidget {
  const FoodDashApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      // The colour of the phone's clock and battery on screens without a dark
      // header. AppHeader and AppBar choose white for themselves.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: context.isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: PushListener(child: child!),
      ),
    );
  }
}
