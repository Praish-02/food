import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/app/routes.dart';
import 'package:food/core/core.dart';
import 'package:food/features/auth/presentation/login_screen.dart';
import 'package:food/features/cart/data/cart.dart';
import 'package:food/features/cart/presentation/cart_screen.dart';
import 'package:food/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:food/features/cart/presentation/widgets/view_cart_bar.dart';
import 'package:food/features/catalog/data/menu_item.dart';
import 'package:food/features/home/presentation/home_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_detail_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_list_screen.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeServer server;

  /// What the server answers for restaurant 3, "Wok Express".
  late FutureOr<ResponseBody> Function() onRestaurant;

  setUp(() {
    onRestaurant = () => FakeServer.json(restaurantDetailJson());
    server = FakeServer(
      (request) => switch (request.path) {
        ApiEndpoints.home => FakeServer.json(homeJson()),
        ApiEndpoints.restaurants => FakeServer.json(pageJson([1])),
        '/restaurants/3/' => onRestaurant(),
        '/restaurants/8/' => FakeServer.json({
            ...restaurantDetailJson(
              id: 8,
              menu: [menuItemJson(id: 80, name: 'Ramen', price: '250.00')],
            ),
            'name': 'Ramen Bar',
          }),
        _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
      },
    );
  });

  /// Phone storage with [quantity] bowls of ₹180 in the cart.
  FakePrefs withBowls(int quantity, {String price = '180.00'}) => FakePrefs(
        cartJson: jsonEncode(
          const Cart(restaurantId: 3, restaurantName: 'Wok Express')
              .withQuantity(
                MenuItem.fromJson(menuItemJson(price: price)),
                quantity,
              )
              .toJson(),
        ),
      );

  Finder inBar(Finder finder) =>
      find.descendant(of: find.byType(ViewCartBar), matching: finder);
  Finder inCart(Finder finder) =>
      find.descendant(of: find.byType(CartScreen), matching: finder);

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  Future<void> openCart(WidgetTester tester, FakePrefs prefs) async {
    await tester.pumpApp(server, prefs: prefs);
    router(tester).go(AppRoutes.cart);
    await tester.runFrames();
  }

  bool canCheckOut(WidgetTester tester) =>
      tester
          .widget<ElevatedButton>(
            find.ancestor(
              of: find.text(AppStrings.checkout),
              matching: find.byWidgetPredicate((w) => w is ElevatedButton),
            ),
          )
          .onPressed !=
      null;

  group('adding', () {
    testWidgets('on Home: the round +, then + and -', (tester) async {
      await tester.pumpApp(server);
      expect(inBar(find.text(AppStrings.viewCart)), findsNothing);

      await tester.scrollAndTap(find.byTooltip(AppStrings.addToCart));
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byTooltip(AppStrings.addToCart), findsNothing);
      expect(inBar(find.text('1 item • ₹180')), findsOneWidget);

      await tester.scrollAndTap(find.byTooltip(AppStrings.addOne));
      expect(inBar(find.text('2 items • ₹360')), findsOneWidget);

      await tester.scrollAndTap(find.byTooltip(AppStrings.removeOne));
      await tester.scrollAndTap(find.byTooltip(AppStrings.removeOne));
      expect(find.byTooltip(AppStrings.addToCart), findsOneWidget);
      expect(inBar(find.text(AppStrings.viewCart)), findsNothing);
    });

    testWidgets('on a restaurant page, and the bar opens the cart',
        (tester) async {
      await tester.pumpApp(server);
      unawaited(router(tester).push(AppRoutes.restaurant(3)));
      await tester.runFrames();
      await tester.scrollAndTap(find.text(AppStrings.addToCart).last);
      expect(inBar(find.text('1 item • ₹180')), findsOneWidget);

      await tester.tap(inBar(find.text(AppStrings.viewCart)));
      await tester.runFrames();
      expect(find.byType(CartScreen), findsOneWidget);
      expect(find.byType(RestaurantDetailScreen), findsNothing);
      expect(inCart(find.text('Chilli Chicken Bowl')), findsOneWidget);
    });

    testWidgets('the cart is still there after a restart', (tester) async {
      final prefs = FakePrefs();
      await tester.pumpApp(server, prefs: prefs);
      await tester.scrollAndTap(find.byTooltip(AppStrings.addToCart));

      await tester.pumpWidget(const SizedBox()); // closes the app
      await tester.pumpApp(server, prefs: prefs);
      expect(inBar(find.text('1 item • ₹180')), findsOneWidget);
    });

    testWidgets('a cart that cannot be read is an empty cart', (tester) async {
      for (final broken in ['not json', '[]', '{"items": [{"dish": 1}]}']) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpApp(server, prefs: FakePrefs(cartJson: broken));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(inBar(find.text(AppStrings.viewCart)), findsNothing);
      }
    });
  });

  group('a dish from another restaurant', () {
    Future<FakePrefs> addRamen(WidgetTester tester) async {
      final prefs = withBowls(2);
      await tester.pumpApp(server, prefs: prefs);
      unawaited(router(tester).push(AppRoutes.restaurant(8)));
      await tester.runFrames();
      await tester.scrollAndTap(find.text(AppStrings.addToCart));
      expect(find.text(AppStrings.replaceCartTitle), findsOneWidget);
      return prefs;
    }

    testWidgets('"No" keeps the cart', (tester) async {
      await addRamen(tester);
      await tester.tap(find.text(AppStrings.keepCart));
      await tester.runFrames();
      expect(inBar(find.text('2 items • ₹360')), findsOneWidget);
    });

    testWidgets('"Yes" starts a new cart', (tester) async {
      await addRamen(tester);
      await tester.tap(find.text(AppStrings.replaceCart));
      await tester.runFrames();
      expect(inBar(find.text('1 item • ₹250')), findsOneWidget);

      await tester.tap(inBar(find.text(AppStrings.viewCart)));
      await tester.runFrames();
      expect(inCart(find.text('Ramen Bar')), findsOneWidget);
      expect(find.text('Chilli Chicken Bowl'), findsNothing);
    });
  });

  group('the cart page', () {
    testWidgets('empty: offers the restaurants', (tester) async {
      await openCart(tester, FakePrefs());
      expect(find.text(AppStrings.cartEmpty), findsOneWidget);
      expect(find.text(AppStrings.checkout), findsNothing);
      await tester.tap(find.text(AppStrings.browseRestaurants));
      await tester.runFrames();
      expect(find.byType(RestaurantListScreen), findsOneWidget);
    });

    testWidgets('shows the dishes and the bill', (tester) async {
      await openCart(tester, withBowls(2));
      expect(inCart(find.text('Wok Express')), findsOneWidget);
      expect(find.text('₹180'), findsOneWidget); // one bowl
      expect(find.text('₹360'), findsNWidgets(2)); // the dish, the item total
      expect(find.text('₹20'), findsOneWidget); // delivery
      expect(find.text('₹380'), findsOneWidget); // all together
      expect(find.text(AppStrings.pricesChanged), findsNothing);

      await tester.tap(find.byTooltip(AppStrings.addOne));
      await tester.runFrames();
      expect(find.text('₹560'), findsOneWidget);

      expect(canCheckOut(tester), isTrue);
      // Guests log in first. With a login: see delivery_address_test.dart.
      await tester.tap(find.text(AppStrings.checkout));
      await tester.runFrames();
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('removing the last dish shows the empty cart', (tester) async {
      await openCart(tester, withBowls(1));
      await tester.tap(find.byTooltip(AppStrings.removeOne));
      await tester.runFrames();
      expect(find.text(AppStrings.cartEmpty), findsOneWidget);
    });

    testWidgets('clearing asks first', (tester) async {
      await openCart(tester, withBowls(2));
      await tester.tap(find.byTooltip(AppStrings.clearCart));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.cancel));
      await tester.runFrames();
      expect(find.byType(CartItemTile), findsOneWidget);

      await tester.tap(find.byTooltip(AppStrings.clearCart));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.clearCart));
      await tester.runFrames();
      expect(find.text(AppStrings.cartEmpty), findsOneWidget);
    });

    testWidgets('the restaurant can be opened to add more', (tester) async {
      await openCart(tester, withBowls(1));
      await tester.scrollAndTap(find.text(AppStrings.addMoreDishes));
      final page = tester.widget<RestaurantDetailScreen>(
        find.byType(RestaurantDetailScreen),
      );
      expect(page.restaurantId, 3);
      await tester.pressBack();
      expect(find.byType(CartScreen), findsOneWidget);
    });

    testWidgets('below the minimum order', (tester) async {
      onRestaurant = () => FakeServer.json({
            ...restaurantDetailJson(),
            'min_order_amount': '200.00',
          });
      await openCart(tester, withBowls(1));
      final message = find.text('Add ₹20 more to reach the minimum order');
      expect(message, findsOneWidget);
      expect(canCheckOut(tester), isFalse);

      await tester.tap(find.byTooltip(AppStrings.addOne));
      await tester.runFrames();
      expect(message, findsNothing);
      expect(canCheckOut(tester), isTrue);
    });

    testWidgets('a closed restaurant', (tester) async {
      onRestaurant = () => FakeServer.json(restaurantDetailJson(isOpen: false));
      await openCart(tester, withBowls(1));
      expect(find.text(AppStrings.cartClosed), findsOneWidget);
      expect(canCheckOut(tester), isFalse);
    });

    testWidgets('a sold-out dish has to be removed', (tester) async {
      onRestaurant = () => FakeServer.json(
            restaurantDetailJson(menu: [menuItemJson(isAvailable: false)]),
          );
      await openCart(tester, withBowls(3));
      expect(find.text(AppStrings.cartSoldOut), findsOneWidget);
      expect(canCheckOut(tester), isFalse);
      await tester.tap(find.text(AppStrings.remove));
      await tester.runFrames();
      expect(find.text(AppStrings.cartEmpty), findsOneWidget);
    });

    testWidgets('new prices are used, and the user is told', (tester) async {
      await openCart(tester, withBowls(1, price: '150.00'));
      expect(find.text(AppStrings.pricesChanged), findsOneWidget);
      expect(find.text('₹150'), findsNothing);
      expect(find.text('₹200'), findsOneWidget); // 180 + 20 delivery
    });

    testWidgets('free delivery', (tester) async {
      onRestaurant = () => FakeServer.json({
            ...restaurantDetailJson(),
            'delivery_fee': '0.00',
          });
      await openCart(tester, withBowls(1));
      expect(find.text(AppStrings.free), findsOneWidget);
    });

    testWidgets('without internet the dishes stay, and Retry works',
        (tester) async {
      onRestaurant =
          () => FakeServer.json({'detail': 'Server problem'}, status: 500);
      await openCart(tester, withBowls(2));
      expect(find.byType(CartItemTile), findsOneWidget);
      expect(find.text('Server problem'), findsOneWidget);
      expect(canCheckOut(tester), isFalse);

      onRestaurant = () => FakeServer.json(restaurantDetailJson());
      await tester.tap(find.text(AppStrings.retry));
      await tester.runFrames();
      expect(find.text('₹380'), findsOneWidget);
      expect(canCheckOut(tester), isTrue);
    });

    testWidgets('a removed restaurant', (tester) async {
      onRestaurant =
          () => FakeServer.json({'detail': 'Not found.'}, status: 404);
      await openCart(tester, withBowls(1));
      expect(find.text(AppStrings.cartRestaurantGone), findsOneWidget);
      expect(find.text(AppStrings.retry), findsNothing);
      expect(canCheckOut(tester), isFalse);
    });

    testWidgets('checks the prices every time it is opened, not for every +',
        (tester) async {
      int checks() => server.requests
          .where((request) => request.path == '/restaurants/3/')
          .length;

      await openCart(tester, withBowls(1));
      await tester.tap(find.byTooltip(AppStrings.addOne));
      await tester.runFrames();
      expect(checks(), 1);

      router(tester).go(AppRoutes.home);
      await tester.runFrames();
      expect(checks(), 1);

      onRestaurant = () => FakeServer.json(
            restaurantDetailJson(menu: [menuItemJson(price: '190.00')]),
          );
      router(tester).go(AppRoutes.cart);
      await tester.runFrames();
      expect(checks(), 2);
      expect(find.text('₹400'), findsOneWidget); // 2 x 190 + 20
    });

    testWidgets('a failed pull to refresh keeps the bill', (tester) async {
      await openCart(tester, withBowls(1));
      onRestaurant =
          () => FakeServer.json({'detail': 'Server problem'}, status: 500);
      await tester.fling(
        find.text(AppStrings.itemTotal),
        const Offset(0, 400),
        1000,
      );
      await tester.runFrames();
      expect(find.text('₹200'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text('Server problem'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('pull to refresh checks again', (tester) async {
      await openCart(tester, withBowls(1));
      onRestaurant = () => FakeServer.json(restaurantDetailJson(isOpen: false));
      await tester.fling(
        find.text(AppStrings.itemTotal),
        const Offset(0, 400),
        1000,
      );
      await tester.runFrames();
      expect(find.text(AppStrings.cartClosed), findsOneWidget);
    });
  });

  // An overflow makes a test fail, so these only need to build the screen.
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('fits a small phone with large text (${mode.name})',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      onRestaurant = () => FakeServer.json({
            ...restaurantDetailJson(),
            'min_order_amount': '9000.00',
          });
      await tester.pumpApp(
        server,
        prefs: withBowls(20),
        brightness: mode,
        phoneSize: const Size(320, 640),
      );
      expect(inBar(find.text('20 items • ₹3600')), findsOneWidget);
      await tester.tap(inBar(find.text(AppStrings.viewCart)));
      await tester.runFrames();
      await tester.drag(find.byType(CartItemTile), const Offset(0, -300));
      await tester.runFrames();
      expect(tester.takeException(), isNull);
    });
  }
}
