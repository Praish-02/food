import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/auth/presentation/login_screen.dart';
import 'package:food/features/catalog/data/restaurant_query.dart';
import 'package:food/features/home/presentation/home_screen.dart';
import 'package:food/features/home/presentation/widgets/category_chip.dart';
import 'package:food/features/home/presentation/widgets/home_banner.dart';
import 'package:food/features/home/presentation/widgets/home_header.dart';
import 'package:food/features/onboarding/presentation/onboarding_screen.dart';
import 'package:food/features/profile/presentation/profile_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_detail_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_list_screen.dart';

import '../helpers/fake_server.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

const userJson = {
  'id': 'u1',
  'phone': '+919876543210',
  'name': 'Asha Verma',
  'email': null,
  'role': 'customer',
  'profile_completed': true,
};

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer(
      (request) => switch (request.path) {
        ApiEndpoints.home => FakeServer.json({
            'categories': [categoryJson()],
            'recommended': [restaurantJson(coverImage: null)],
            'popular_dishes': [popularDishJson(restaurantId: 8)],
          }),
        ApiEndpoints.restaurants => FakeServer.json(pageJson([1])),
        ApiEndpoints.userMe => FakeServer.json(userJson),
        ApiEndpoints.sendOtp => FakeServer.json({
            'detail': 'OTP sent.',
            'resend_after': 30,
            'expires_in': 300,
            'dev_otp': '123456', // the app fills it in by itself
          }),
        ApiEndpoints.verifyOtp => FakeServer.json({
            'access': 'access',
            'refresh': 'refresh',
            'is_new_user': false,
            'user': userJson,
          }),
        ApiEndpoints.logout => FakeServer.json(null, status: 204),
        _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
      },
    );
  });

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.runFrames();
  }

  testWidgets('first launch shows the onboarding', (tester) async {
    await tester.pumpApp(server, onboardingSeen: false);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('a returning guest lands on Home', (tester) async {
    await tester.pumpApp(server);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Hello, Guest'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('a logged-in user is greeted by name', (tester) async {
    await tester.pumpApp(server, loggedIn: true);
    expect(find.text('Hello, Asha Verma'), findsOneWidget);
    await openTab(tester, AppStrings.profile);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('+919876543210'), findsOneWidget);
  });

  testWidgets('guests log in to see the profile, and back returns',
      (tester) async {
    await tester.pumpApp(server);
    await openTab(tester, AppStrings.profile);
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.pressBack();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('after logging in, the guest lands on the profile tab',
      (tester) async {
    await tester.pumpApp(server);
    await openTab(tester, AppStrings.profile);
    await tester.enterText(find.byType(TextFormField), '9876543210');
    await tester.tap(find.text(AppStrings.sendOtp));
    await tester.runFrames();
    await tester.tap(find.text(AppStrings.verifyOtp));
    await tester.runFrames();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsOneWidget);

    await openTab(tester, AppStrings.home);
    expect(find.text('Hello, Asha Verma'), findsOneWidget);

    // Logging out leads to the login screen, and from there back to Home.
    await openTab(tester, AppStrings.profile);
    await tester.scrollAndTap(find.text(AppStrings.logout));
    await tester.tap(find.text(AppStrings.logout).last); // "Are you sure?"
    await tester.runFrames();
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(find.text(AppStrings.skipAsGuest));
    await tester.runFrames();
    expect(find.text('Hello, Guest'), findsOneWidget);
  });

  testWidgets('guests can open Search and Cart', (tester) async {
    await tester.pumpApp(server);
    await openTab(tester, AppStrings.search);
    expect(find.byType(RestaurantListScreen), findsOneWidget);
    await openTab(tester, AppStrings.cart);
    expect(find.text(AppStrings.cartComingSoon), findsOneWidget);
  });

  testWidgets('back on another tab goes to Home first', (tester) async {
    await tester.pumpApp(server);
    await openTab(tester, AppStrings.cart);
    await tester.pressBack();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(AppStrings.cartComingSoon), findsNothing);
  });

  group('light and dark', () {
    Brightness brightness(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(HomeScreen))).brightness;

    testWidgets('the button switches, and the choice is saved',
        (tester) async {
      final prefs = FakePrefs();
      await tester.pumpApp(server, prefs: prefs);
      expect(brightness(tester), Brightness.light);

      await tester.tap(find.byTooltip(AppStrings.useDarkMode));
      await tester.runFrames();
      expect(brightness(tester), Brightness.dark);
      expect(prefs.themeMode, ThemeMode.dark);

      await tester.tap(find.byTooltip(AppStrings.useLightMode));
      await tester.runFrames();
      expect(brightness(tester), Brightness.light);
      expect(prefs.themeMode, ThemeMode.light);
    });

    testWidgets('the saved choice wins from the setting of the phone',
        (tester) async {
      await tester.pumpApp(
        server,
        prefs: FakePrefs(themeMode: ThemeMode.light),
        brightness: ThemeMode.dark,
      );
      expect(brightness(tester), Brightness.light);
    });

    testWidgets('without a choice it follows the phone', (tester) async {
      await tester.pumpApp(server, brightness: ThemeMode.dark);
      expect(brightness(tester), Brightness.dark);
    });
  });

  group('from Home', () {
    // The bottom bar also has a Cart and a Profile button.
    Finder inHeader(Finder matching) =>
        find.descendant(of: find.byType(HomeHeader), matching: matching);

    RestaurantQuery query(WidgetTester tester) => tester
        .widget<RestaurantListScreen>(find.byType(RestaurantListScreen))
        .query;

    testWidgets('a category opens the filtered list', (tester) async {
      await tester.pumpApp(server);
      await tester.scrollAndTap(find.byType(CategoryChip));
      expect(query(tester), const RestaurantQuery(categorySlug: 'noodles'));

      // Tapping the Search tab again clears the filter.
      await openTab(tester, AppStrings.search);
      expect(query(tester), const RestaurantQuery());
    });

    testWidgets('"See all" opens the featured list', (tester) async {
      await tester.pumpApp(server);
      await tester.scrollAndTap(find.text(AppStrings.seeAll));
      expect(query(tester), const RestaurantQuery(isFeatured: true));
    });

    testWidgets('the banner and "All" open the whole list', (tester) async {
      await tester.pumpApp(server);
      await tester.scrollAndTap(find.byType(HomeBanner));
      expect(query(tester), const RestaurantQuery());

      await openTab(tester, AppStrings.home);
      await tester.scrollAndTap(find.text(AppStrings.all));
      expect(query(tester), const RestaurantQuery());
    });

    testWidgets('the sort button opens the sorted list', (tester) async {
      await tester.pumpApp(server);
      await tester.tap(find.byTooltip(AppStrings.sort));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.sortDeliveryTime));
      await tester.runFrames();
      expect(
        query(tester),
        const RestaurantQuery(ordering: RestaurantOrdering.deliveryTime),
      );
    });

    testWidgets('closing the sort sheet changes nothing', (tester) async {
      await tester.pumpApp(server);
      await tester.tap(find.byTooltip(AppStrings.sort));
      await tester.runFrames();
      await tester.pressBack();
      expect(find.text(AppStrings.sortBy), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('the cart button opens the cart', (tester) async {
      await tester.pumpApp(server);
      await tester.tap(inHeader(find.byTooltip(AppStrings.cart)));
      await tester.runFrames();
      expect(find.text(AppStrings.cartComingSoon), findsOneWidget);
    });

    testWidgets('the profile button asks guests to log in', (tester) async {
      await tester.pumpApp(server);
      await tester.tap(inHeader(find.byTooltip(AppStrings.profile)));
      await tester.runFrames();
      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.pressBack();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('the profile button shows the first letter of the name',
        (tester) async {
      await tester.pumpApp(server, loggedIn: true);
      await tester.tap(inHeader(find.text('A')));
      await tester.runFrames();
      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('the search bar opens the Search tab', (tester) async {
      await tester.pumpApp(server);
      // tapAt, because the text field itself doesn't receive the tap.
      await tester.tapAt(tester.getCenter(find.text(AppStrings.searchHint)));
      await tester.runFrames();
      expect(find.byType(RestaurantListScreen), findsOneWidget);
    });

    testWidgets('a restaurant opens, and back returns', (tester) async {
      await tester.pumpApp(server);
      await tester.scrollAndTap(find.text('4.5')); // the recommended card
      final detail = tester.widget<RestaurantDetailScreen>(
        find.byType(RestaurantDetailScreen),
      );
      expect(detail.restaurantId, 3);
      expect(find.byType(BottomNavigationBar), findsNothing);
      await tester.pressBack();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('a popular dish opens its restaurant', (tester) async {
      await tester.pumpApp(server);
      await tester.scrollAndTap(find.text('Chilli Chicken Bowl'));
      final detail = tester.widget<RestaurantDetailScreen>(
        find.byType(RestaurantDetailScreen),
      );
      expect(detail.restaurantId, 8);
    });
  });
}
