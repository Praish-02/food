import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/storage/app_prefs.dart';
import '../dev/theme_showcase.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/otp_screen.dart';
import '../features/auth/presentation/profile_setup_screen.dart';
import '../features/cart/presentation/cart_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/restaurant/presentation/restaurant_detail_screen.dart';
import '../features/restaurant/presentation/restaurant_list_screen.dart';
import 'main_shell.dart';
import 'routes.dart';

/// Screens for getting in. A logged-in user is sent past them.
const _entryRoutes = {
  AppRoutes.splash,
  AppRoutes.onboarding,
  AppRoutes.login,
  AppRoutes.otp,
  AppRoutes.profileSetup,
};

/// Screens that need a login. Guests are sent to the login screen first.
/// Add checkout, orders and addresses here when they exist.
const _protectedRoutes = {
  AppRoutes.profile,
  AppRoutes.profileSetup,
};

final routerProvider = Provider<GoRouter>((ref) {
  // Re-runs the redirect below whenever the login state changes.
  final auth = ValueNotifier<AuthState>(ref.read(authControllerProvider));
  ref.listen(authControllerProvider, (_, next) => auth.value = next);
  final prefs = ref.read(appPrefsProvider);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: auth,
    redirect: (_, state) => _redirect(auth.value, prefs, state),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, state) =>
            LoginScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, state) => OtpScreen(
          phone: state.uri.queryParameters['phone'] ?? '',
          from: state.uri.queryParameters['from'],
          sent: state.extra as OtpSent?,
        ),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (_, _) => const ProfileSetupScreen(),
      ),
      // The tabs. MainShell draws the bottom bar around the current one.
      // Same order as the buttons in MainShell!
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.restaurants,
                builder: (_, state) {
                  final parameters = state.uri.queryParameters;
                  return RestaurantListScreen(
                    categorySlug: parameters['category'] ?? '',
                    search: parameters['q'] ?? '',
                    isFeatured: parameters['featured'] == 'true',
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.cart,
                builder: (_, _) => const CartScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      // Outside the tabs, so it covers the whole screen.
      GoRoute(
        path: AppRoutes.restaurantPattern,
        builder: (_, state) => RestaurantDetailScreen(
          // No restaurant has id 0: a broken link shows "not found".
          restaurantId: int.tryParse(state.pathParameters['id']!) ?? 0,
        ),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.devTheme,
          builder: (_, _) => const ThemeShowcase(),
        ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    auth.dispose();
  });
  return router;
});

/// Decides where the user may go. Runs before every navigation and
/// whenever the login state changes. Returns null to allow the move.
String? _redirect(AuthState auth, AppPrefs prefs, GoRouterState state) {
  // The screen on top. (After a push, state.uri still shows the screen
  // underneath, so it can't be used to know where the user is.)
  final top = state.topRoute;
  final location = top is GoRoute ? top.path : state.matchedLocation;

  // Still checking saved tokens: only the splash.
  if (auth.status == AuthStatus.loading) {
    return location == AppRoutes.splash ? null : AppRoutes.splash;
  }

  if (auth.isLoggedIn) {
    // A new user must finish the profile before anything else.
    if (auth.needsProfile) {
      return location == AppRoutes.profileSetup ? null : AppRoutes.profileSetup;
    }
    // Done logging in: continue to where they wanted to go, or home.
    if (_entryRoutes.contains(location)) {
      return _safeFrom(state.uri.queryParameters['from']) ?? AppRoutes.home;
    }
    return null;
  }

  // Logged out (guest).
  if (!prefs.onboardingSeen) {
    return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
  }
  // Guests can browse right away. They log in from the Profile tab.
  if (location == AppRoutes.splash) return AppRoutes.home;
  if (_protectedRoutes.contains(location)) {
    // Remember the screen, so the user lands there after logging in.
    return AppRoutes.loginThen(location);
  }
  return null;
}

/// Only in-app screens that make sense after a login.
String? _safeFrom(String? from) {
  if (from == null || !from.startsWith('/')) return null;
  return _entryRoutes.contains(Uri.parse(from).path) ? null : from;
}
