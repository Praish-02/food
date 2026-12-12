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
import 'package:food/features/cart/presentation/widgets/cart_message.dart';
import 'package:food/features/catalog/data/menu_item.dart';
import 'package:food/features/home/presentation/home_screen.dart';
import 'package:food/features/orders/presentation/checkout_screen.dart';
import 'package:food/features/orders/presentation/order_screen.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeServer server;
  late FakePrefs prefs;

  /// What the server answers when an order is placed.
  late FutureOr<ResponseBody> Function(Json body) onPlace;

  /// The dishes of restaurant 3, and whether it is open.
  late List<Json> menu;
  late bool isOpen;
  late List<Json> addresses;

  ResponseBody problem(String code, String detail) =>
      FakeServer.json({'detail': detail, 'code': code}, status: 409);

  setUp(() {
    onPlace = (_) => FakeServer.json(orderJson(), status: 201);
    menu = [menuItemJson()];
    isOpen = true;
    addresses = [addressJson()];
    prefs = FakePrefs(
      cartJson: jsonEncode(
        const Cart(restaurantId: 3, restaurantName: 'Wok Express')
            .withQuantity(MenuItem.fromJson(menuItemJson()), 2)
            .toJson(),
      ),
    );
    server = FakeServer((request) {
      if (request.path == ApiEndpoints.orders) {
        return onPlace(request.data as Json);
      }
      return switch (request.path) {
        ApiEndpoints.home => FakeServer.json(homeJson()),
        ApiEndpoints.userMe => FakeServer.json(userJson),
        ApiEndpoints.addresses => FakeServer.json(addresses),
        '/restaurants/3/' =>
          FakeServer.json(restaurantDetailJson(isOpen: isOpen, menu: menu)),
        '/orders/12/' => FakeServer.json(orderJson()),
        _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
      };
    });
  });

  /// What was sent to place an order, oldest first.
  List<Json> sent() => [
        for (final request in server.requests)
          if (request.method == 'POST' && request.path == ApiEndpoints.orders)
            request.data as Json,
      ];

  Cart savedCart() =>
      Cart.fromJson(jsonDecode(prefs.cartJson!) as Map<String, dynamic>);

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  Finder placeOrderButton() => find.ancestor(
        of: find.textContaining(AppStrings.placeOrder),
        matching: find.byType(ElevatedButton),
      );
  bool canOrder(WidgetTester tester) =>
      tester.widget<ElevatedButton>(placeOrderButton()).onPressed != null;

  /// Cart → Checkout, like a user.
  Future<void> openCheckout(
    WidgetTester tester, {
    ThemeMode? brightness,
    Size phoneSize = const Size(412, 915),
  }) async {
    await tester.pumpApp(
      server,
      loggedIn: true,
      prefs: prefs,
      brightness: brightness,
      phoneSize: phoneSize,
    );
    router(tester).go(AppRoutes.cart);
    await tester.runFrames();
    await tester.tap(find.text(AppStrings.checkout));
    await tester.runFrames();
    expect(find.byType(CheckoutScreen), findsOneWidget);
  }

  Future<void> placeOrder(WidgetTester tester) async {
    await tester.tap(placeOrderButton());
    await tester.runFrames();
  }

  group('placing an order', () {
    testWidgets('shows everything first', (tester) async {
      await openCheckout(tester);
      expect(find.textContaining('Flat 12'), findsOneWidget);
      expect(find.text('Wok Express'), findsOneWidget);
      expect(find.text('2 x Chilli Chicken Bowl'), findsOneWidget);
      expect(find.text(AppStrings.cashOnDelivery), findsOneWidget);
      expect(find.text('Place Order • ₹380'), findsOneWidget);
      expect(sent(), isEmpty);
    });

    testWidgets('sends the dishes, and shows the order', (tester) async {
      await openCheckout(tester);
      await placeOrder(tester);

      final body = sent().single;
      expect(body.remove('request_id'), matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(body, {
        'address': 1,
        'items': [
          {'menu_item': 11, 'quantity': 2},
        ],
        'expected_total': '380.00',
      });

      expect(find.byType(OrderScreen), findsOneWidget);
      expect(find.text(AppStrings.orderPlaced), findsOneWidget);
      expect(find.text('Order #12'), findsOneWidget);
      expect(find.text(AppStrings.statusPlacedInfo), findsOneWidget);
      expect(savedCart().isEmpty, isTrue);

      // Back goes to Home, and not to the checkout or the empty cart.
      await tester.pressBack();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(OrderScreen), findsNothing);
      expect(find.byType(CheckoutScreen), findsNothing);
    });

    testWidgets('waits for Django, also when the user taps back',
        (tester) async {
      final answer = Completer<ResponseBody>();
      onPlace = (_) => answer.future;
      await openCheckout(tester);
      await tester.tap(placeOrderButton());
      await tester.tap(placeOrderButton()); // a fast double tap
      await tester.runFrames();

      expect(
        find.descendant(
          of: find.byType(ElevatedButton),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.pressBack();
      await tester.tap(find.byType(BackButton));
      await tester.tap(find.text(AppStrings.edit), warnIfMissed: false);
      await tester.tap(
        find.text(AppStrings.changeAddress),
        warnIfMissed: false,
      );
      await tester.runFrames();
      expect(find.byType(CheckoutScreen), findsOneWidget);
      expect(find.text(AppStrings.deliverTo), findsNothing);
      expect(savedCart().isEmpty, isFalse);

      answer.complete(FakeServer.json(orderJson(), status: 201));
      await tester.runFrames();
      expect(find.byType(OrderScreen), findsOneWidget);
      expect(sent(), hasLength(1));
    });

    testWidgets('to another address', (tester) async {
      addresses = [
        addressJson(),
        addressJson(id: 2, house: 'Office 3', isDefault: false),
      ];
      await openCheckout(tester);
      await tester.tap(find.text(AppStrings.changeAddress));
      await tester.runFrames();
      await tester.tap(find.textContaining('Office 3').last);
      await tester.runFrames();
      await placeOrder(tester);
      expect(sent().single['address'], 2);
    });

    testWidgets('Edit goes back to the cart', (tester) async {
      await openCheckout(tester);
      await tester.tap(find.text(AppStrings.edit));
      await tester.runFrames();
      expect(find.byType(CheckoutScreen), findsNothing);
      expect(find.byType(CartScreen), findsOneWidget);
    });
  });

  group('trying again', () {
    testWidgets('after a lost connection sends the same order', (tester) async {
      onPlace = (_) => throw const SocketTrouble();
      await openCheckout(tester);
      await placeOrder(tester);
      expect(find.byType(CheckoutScreen), findsOneWidget);
      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(savedCart().quantityOf(11), 2);
      expect(canOrder(tester), isTrue);

      // Django did get the first one: it answers 200 with that order.
      onPlace = (_) => FakeServer.json(orderJson());
      await placeOrder(tester);
      expect(find.text(AppStrings.orderPlaced), findsOneWidget);
      expect(sent(), hasLength(2));
      expect(sent()[1], sent()[0]);
      expect(savedCart().isEmpty, isTrue);
    });

    testWidgets('also after the app was closed', (tester) async {
      onPlace = (_) => throw const SocketTrouble();
      await openCheckout(tester);
      await placeOrder(tester);
      // The app can be closed at any moment, so the id is saved already.
      expect(savedCart().requestId, sent().single['request_id']);
    });

    testWidgets('with other dishes is another order', (tester) async {
      onPlace = (_) => throw const SocketTrouble();
      await openCheckout(tester);
      await placeOrder(tester);

      await tester.tap(find.text(AppStrings.edit));
      await tester.runFrames();
      await tester.tap(find.byTooltip(AppStrings.addOne));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.checkout));
      await tester.runFrames();
      onPlace = (_) => FakeServer.json(orderJson(), status: 201);
      await placeOrder(tester);

      expect(sent(), hasLength(2));
      expect(sent()[1]['expected_total'], '560.00');
      expect(sent()[1]['request_id'], isNot(sent()[0]['request_id']));
    });

    testWidgets('when the first order is finished, orders again',
        (tester) async {
      final answers = [
        FakeServer.json(orderJson(id: 5, status: 'delivered')),
        FakeServer.json(orderJson(), status: 201),
      ];
      onPlace = (_) => answers.removeAt(0);
      await openCheckout(tester);
      await placeOrder(tester);
      expect(sent(), hasLength(2));
      expect(sent()[1]['request_id'], isNot(sent()[0]['request_id']));
      expect(find.text('Order #12'), findsOneWidget);
    });
  });

  group('when something changed in the meantime', () {
    testWidgets('a price: shows the new total before ordering again',
        (tester) async {
      await openCheckout(tester);
      menu = [menuItemJson(price: '200.00')];
      onPlace = (_) => problem('price_changed', 'The total is now ₹420.');
      await placeOrder(tester);
      expect(find.byType(CheckoutScreen), findsOneWidget);
      expect(find.text('The total is now ₹420.'), findsOneWidget);
      expect(find.text('Place Order • ₹420'), findsOneWidget);
      expect(savedCart().itemTotal, 400);

      onPlace = (_) => FakeServer.json(orderJson(), status: 201);
      await placeOrder(tester);
      expect(sent().last['expected_total'], '420.00');
      expect(find.byType(OrderScreen), findsOneWidget);
    });

    testWidgets('the button is off until the new price is known',
        (tester) async {
      await openCheckout(tester);
      final newMenu = Completer<ResponseBody>();
      final answer = server.onRequest;
      server.onRequest = (request) => request.path == '/restaurants/3/'
          ? newMenu.future
          : answer(request);
      onPlace = (_) => problem('price_changed', 'The total is now ₹420.');
      await placeOrder(tester);
      expect(canOrder(tester), isFalse);

      newMenu.complete(
        FakeServer.json(
          restaurantDetailJson(menu: [menuItemJson(price: '200.00')]),
        ),
      );
      await tester.runFrames();
      expect(canOrder(tester), isTrue);
    });

    testWidgets('a dish is sold out', (tester) async {
      await openCheckout(tester);
      menu = [menuItemJson(isAvailable: false)];
      onPlace = (_) => problem('sold_out', 'Bowl is sold out.');
      await placeOrder(tester);
      expect(find.text(AppStrings.soldOut), findsOneWidget);
      expect(find.text(AppStrings.cartSoldOut), findsOneWidget);
      expect(canOrder(tester), isFalse);
    });

    testWidgets('the restaurant closed', (tester) async {
      await openCheckout(tester);
      isOpen = false;
      onPlace = (_) => problem('closed', 'Closed.');
      await placeOrder(tester);
      expect(find.text(AppStrings.cartClosed), findsOneWidget);
      expect(canOrder(tester), isFalse);
      expect(savedCart().isEmpty, isFalse);
    });

    testWidgets('the address was deleted: shows the next one', (tester) async {
      await openCheckout(tester);
      addresses = [addressJson(id: 2, house: 'Office 3')];
      onPlace = (_) => problem('address_gone', 'Choose another address.');
      await placeOrder(tester);
      expect(find.text('Choose another address.'), findsOneWidget);
      expect(find.textContaining('Office 3'), findsOneWidget);
      expect(find.textContaining('Flat 12'), findsNothing);
    });

    testWidgets('the last address was deleted', (tester) async {
      await openCheckout(tester);
      addresses = [];
      onPlace = (_) => problem('address_gone', 'Choose another address.');
      await placeOrder(tester);
      expect(find.text(AppStrings.noAddressesSubtitle), findsOneWidget);
      expect(canOrder(tester), isFalse);
    });

    testWidgets('a message disappears with the next try', (tester) async {
      onPlace = (_) => FakeServer.json({'detail': 'Oops'}, status: 500);
      await openCheckout(tester);
      await placeOrder(tester);
      expect(find.widgetWithText(CartMessage, 'Oops'), findsOneWidget);

      final answer = Completer<ResponseBody>();
      onPlace = (_) => answer.future;
      await placeOrder(tester);
      expect(find.text('Oops'), findsNothing);
      answer.complete(FakeServer.json(orderJson(), status: 201));
      await tester.runFrames();
      expect(find.byType(OrderScreen), findsOneWidget);
    });
  });

  testWidgets('guests log in first', (tester) async {
    await tester.pumpApp(server, prefs: prefs);
    router(tester).go(AppRoutes.checkout);
    await tester.runFrames();
    expect(find.byType(CheckoutScreen), findsNothing);
    expect(
      tester.widget<LoginScreen>(find.byType(LoginScreen)).from,
      AppRoutes.cart,
    );
  });

  for (final brightness in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('fits a small phone with large letters (${brightness.name})',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openCheckout(
        tester,
        brightness: brightness,
        phoneSize: const Size(320, 568),
      );
      await tester.scrollUntilVisible(
        find.text(AppStrings.grandTotal),
        100,
        scrollable: find.descendant(
          of: find.byType(CheckoutScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await placeOrder(tester);
      expect(find.text(AppStrings.orderPlaced), findsOneWidget);
    });
  }
}

/// No internet.
class SocketTrouble implements Exception {
  const SocketTrouble();
}
