import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/storage/app_prefs.dart';
import '../dev/theme_showcase.dart';
import '../features/addresses/presentation/address_form_screen.dart';
import '../features/addresses/presentation/address_list_screen.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/otp_screen.dart';
import '../features/auth/presentation/profile_setup_screen.dart';
import '../features/cart/presentation/cart_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/notifications/presentation/offers_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/orders/presentation/checkout_screen.dart';
import '../features/orders/presentation/order_list_screen.dart';
import '../features/orders/presentation/order_screen.dart';
import '../features/feedback/presentation/feedback_screen.dart';
import '../features/profile/presentation/about_screen.dart';
import '../features/profile/presentation/account_screen.dart';
import '../features/profile/presentation/delete_account_screen.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/profile/presentation/notification_settings_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/settings_screen.dart';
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
/// On the right is the screen that opens after that: for the addresses it is
/// the profile, so that there is a screen to go back to.
const _protectedRoutes = {
  AppRoutes.profile: AppRoutes.profile,
  AppRoutes.profileSetup: AppRoutes.profileSetup,
  AppRoutes.addresses: AppRoutes.profile,
  AppRoutes.addressForm: AppRoutes.profile,
  AppRoutes.checkout: AppRoutes.cart,
  AppRoutes.orders: AppRoutes.profile,
  AppRoutes.orderPattern: AppRoutes.profile,
  AppRoutes.account: AppRoutes.profile,
  AppRoutes.editProfile: AppRoutes.profile,
  AppRoutes.deleteAccount: AppRoutes.profile,
  AppRoutes.settings: AppRoutes.profile,
  AppRoutes.notificationSettings: AppRoutes.profile,
  AppRoutes.feedback: AppRoutes.profile,
};

final routerProvider = Provider<GoRouter>((ref) {
  // Re-runs the redirect below whenever the login state changes: logged in
  // or out, or the profile still to fill in. Not for a new name or email:
  // that moves nobody, and re-running would bring back the Edit Profile page
  // while it closes.
  final auth = ValueNotifier<AuthState>(ref.read(authControllerProvider));
  ref.listen(authControllerProvider, (previous, next) {
    if (previous?.status != next.status ||
        previous?.needsProfile != next.needsProfile) {
      auth.value = next;
    }
  });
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
                builder: (_, state) => RestaurantListScreen(
                  query: AppRoutes.restaurantQueryFrom(state.uri),
                ),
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
      GoRoute(
        path: AppRoutes.addresses,
        builder: (_, _) => const AddressListScreen(),
      ),
      GoRoute(
        path: AppRoutes.addressForm,
        builder: (_, state) => AddressFormScreen(
          addressId: int.tryParse(state.uri.queryParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (_, _) => const CheckoutScreen(),
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (_, _) => const OrderListScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderPattern,
        builder: (_, state) => OrderScreen(
          // No order has id 0: a broken link shows "not found".
          orderId: int.tryParse(state.pathParameters['id']!) ?? 0,
          justPlaced: state.uri.queryParameters['placed'] == 'true',
        ),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (_, _) => const AccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.deleteAccount,
        builder: (_, _) => const DeleteAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.notificationSettings,
        builder: (_, _) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.feedback,
        builder: (_, _) => const FeedbackScreen(),
      ),
      // Not protected: nothing personal on it.
      GoRoute(
        path: AppRoutes.about,
        builder: (_, _) => const AboutScreen(),
      ),
      // Not protected: guests get the offers too.
      GoRoute(
        path: AppRoutes.offers,
        builder: (_, _) => const OffersScreen(),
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
      return location == AppRoutes.profileSetup
          ? null
          : AppRoutes.profileSetupThen(state.uri.queryParameters['from']);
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
  final afterLogin = _protectedRoutes[location];
  return afterLogin == null ? null : AppRoutes.loginThen(afterLogin);
}

/// Only in-app screens that make sense after a login.
String? _safeFrom(String? from) {
  if (from == null || !from.startsWith('/')) return null;
  return _entryRoutes.contains(Uri.parse(from).path) ? null : from;
}
