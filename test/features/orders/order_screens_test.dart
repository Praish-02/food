import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/app/routes.dart';
import 'package:food/core/core.dart';
import 'package:food/features/auth/presentation/login_screen.dart';
import 'package:food/features/orders/presentation/order_list_screen.dart';
import 'package:food/features/orders/presentation/order_screen.dart';
import 'package:food/features/orders/presentation/widgets/order_row.dart';
import 'package:food/features/profile/presentation/profile_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_detail_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_list_screen.dart';
import 'package:food/shared/shared.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeServer server;

  /// What Django has saved, the newest first.
  late List<Json> saved;
  late FutureOr<ResponseBody> Function(int page) onList;
  late FutureOr<ResponseBody> Function(int id) onOrder;
  late FutureOr<ResponseBody> Function(int id) onCancel;

  ResponseBody serverProblem() =>
      FakeServer.json({'detail': 'Server problem'}, status: 500);

  /// Two orders per page.
  ResponseBody page(int page) => FakeServer.json({
        'count': saved.length,
        'next': saved.length > page * 2 ? 'http://test/orders/?page=x' : null,
        'previous': null,
        'results': saved.skip((page - 1) * 2).take(2).toList(),
      });

  ResponseBody order(int id) {
    final order = saved.where((order) => order['id'] == id).firstOrNull;
    return order == null
        ? FakeServer.json({'detail': 'No such order.'}, status: 404)
        : FakeServer.json(order);
  }

  /// What the restaurant does in the admin panel.
  void setStatus(int id, String status) => saved = [
        for (final order in saved)
          order['id'] == id
              ? {
                  ...order,
                  'status': status,
                  'can_cancel': status == 'placed',
                }
              : order,
      ];

  setUp(() {
    saved = [
      orderJson(),
      orderJson(id: 11, status: 'delivered', restaurantName: 'Pizza Junction'),
    ];
    onList = page;
    onOrder = order;
    onCancel = (id) {
      setStatus(id, 'cancelled');
      return order(id);
    };
    server = FakeServer((request) {
      final path = request.path;
      if (path == ApiEndpoints.orders) {
        return onList(request.queryParameters['page'] as int);
      }
      if (path.startsWith(ApiEndpoints.orders)) {
        final id = int.parse(path.split('/')[2]);
        return path.endsWith('/cancel/') ? onCancel(id) : onOrder(id);
      }
      return switch (path) {
        ApiEndpoints.home => FakeServer.json(homeJson()),
        ApiEndpoints.userMe => FakeServer.json(userJson),
        ApiEndpoints.addresses => FakeServer.json(<Json>[]),
        ApiEndpoints.restaurants => FakeServer.json(pageJson([1])),
        '/restaurants/3/' => FakeServer.json(restaurantDetailJson()),
        _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
      };
    });
  });

  int requests(String path) =>
      server.requests.where((request) => request.path == path).length;

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  Finder row(String text) =>
      find.ancestor(of: find.text(text), matching: find.byType(OrderRow));
  Finder inRow(String restaurant, String text) =>
      find.descendant(of: row(restaurant), matching: find.text(text));

  Future<void> start(
    WidgetTester tester, {
    ThemeMode? brightness,
    Size phoneSize = const Size(412, 915),
  }) =>
      tester.pumpApp(
        server,
        loggedIn: true,
        brightness: brightness,
        phoneSize: phoneSize,
      );

  /// Profile → My Orders.
  Future<void> openList(WidgetTester tester) async {
    await start(tester);
    router(tester).go(AppRoutes.profile);
    await tester.runFrames();
    await tester.tap(find.text(AppStrings.myOrders));
    await tester.runFrames();
  }

  Future<void> openOrder(WidgetTester tester, {int id = 12}) async {
    await start(tester);
    unawaited(router(tester).push(AppRoutes.order(id)));
    await tester.runFrames();
  }

  Future<void> pullDown(WidgetTester tester) async {
    await tester.fling(
      find.bySubtype<ScrollView>().last,
      const Offset(0, 400),
      1000,
    );
    await tester.runFrames();
  }

  Future<void> cancel(WidgetTester tester) async {
    await tester.scrollAndTap(find.text(AppStrings.cancelOrder));
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text(AppStrings.cancelOrder),
      ),
    );
    await tester.runFrames();
  }

  group('My Orders', () {
    testWidgets('shows the orders, and opens one', (tester) async {
      await openList(tester);
      expect(find.byType(OrderRow), findsNWidgets(2));
      // In one card: no gap between the orders, only a line.
      expect(
        tester.getTopLeft(row('Pizza Junction')).dy -
            tester.getBottomLeft(row('Wok Express')).dy,
        1,
      );
      expect(inRow('Wok Express', AppStrings.statusPlaced), findsOneWidget);
      expect(
        inRow('Wok Express', '2 x Chilli Chicken Bowl'),
        findsOneWidget,
      );
      expect(inRow('Wok Express', '₹380'), findsOneWidget);
      expect(
        inRow('Pizza Junction', AppStrings.statusDelivered),
        findsOneWidget,
      );

      await tester.tap(row('Pizza Junction'));
      await tester.runFrames();
      expect(find.text('Order #11'), findsOneWidget);
      expect(find.text(AppStrings.orderPlaced), findsNothing);

      await tester.pressBack();
      expect(find.byType(OrderListScreen), findsOneWidget);
      await tester.pressBack();
      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('without orders', (tester) async {
      saved = [];
      await openList(tester);
      expect(find.text(AppStrings.noOrders), findsOneWidget);
      await tester.tap(find.text(AppStrings.browseRestaurants));
      await tester.runFrames();
      expect(find.byType(RestaurantListScreen), findsOneWidget);
    });

    testWidgets('an error can be tried again', (tester) async {
      onList = (_) => serverProblem();
      await openList(tester);
      expect(find.text('Server problem'), findsOneWidget);

      onList = page;
      await tester.tap(find.text(AppStrings.retry));
      await tester.runFrames();
      expect(find.byType(OrderRow), findsNWidgets(2));
    });

    testWidgets('pull down for the newest status', (tester) async {
      await openList(tester);
      setStatus(12, 'accepted');
      await pullDown(tester);
      expect(inRow('Wok Express', AppStrings.statusAccepted), findsOneWidget);

      // Without internet, the old list stays.
      onList = (_) => serverProblem();
      await pullDown(tester);
      expect(find.text('Server problem'), findsOneWidget);
      expect(find.byType(OrderRow), findsNWidgets(2));
    });

    group('with more pages', () {
      setUp(() {
        saved = [
          for (var id = 15; id > 10; id--)
            orderJson(id: id, restaurantName: 'Restaurant $id'),
        ];
      });

      Future<void> scrollTo(WidgetTester tester, Finder finder) =>
          tester.scrollUntilVisible(
            finder,
            200,
            scrollable: find.descendant(
              of: find.byType(OrderListScreen),
              matching: find.byType(Scrollable),
            ),
          );

      testWidgets('loads them all, and every order once', (tester) async {
        onList = (number) {
          final answer = page(number);
          // A new order: the last one of page 1 comes again on page 2.
          if (number == 1) {
            saved = [orderJson(id: 16, restaurantName: 'Newest'), ...saved];
          }
          return answer;
        };
        await openList(tester);
        await tester.runFrames();
        for (final id in [15, 14, 13, 12, 11]) {
          await scrollTo(tester, find.text('Restaurant $id'));
          await tester.runFrames();
          expect(find.text('Restaurant $id'), findsOneWidget);
        }
        expect(find.byType(LoadMoreRow), findsNothing);
        expect(requests(ApiEndpoints.orders), 3);
      });

      testWidgets('a page that fails can be tried again', (tester) async {
        onList = (number) => number == 1 ? page(1) : serverProblem();
        await openList(tester);
        await tester.runFrames();
        expect(find.text('Restaurant 15'), findsOneWidget);
        expect(find.text('Server problem'), findsOneWidget);
        expect(requests(ApiEndpoints.orders), 2); // not again by itself

        onList = page;
        await tester.tap(find.text(AppStrings.retry));
        await tester.runFrames();
        expect(find.text('Restaurant 13'), findsOneWidget);
      });

      testWidgets('a page that comes after a refresh is ignored',
          (tester) async {
        final page2 = Completer<ResponseBody>();
        onList = (number) => number == 1 ? page(1) : page2.future;
        await openList(tester);

        onList = (number) => number == 1 ? page(1) : page(2);
        saved = [orderJson(id: 20, restaurantName: 'Newest')];
        await pullDown(tester);
        expect(find.text('Newest'), findsOneWidget);
        page2.complete(
          FakeServer.json({
            'count': 5,
            'next': null,
            'previous': null,
            'results': [orderJson(id: 13, restaurantName: 'Too late')],
          }),
        );
        await tester.runFrames();
        expect(find.text('Newest'), findsOneWidget);
        expect(find.text('Too late'), findsNothing);
      });

      testWidgets('going back while a page loads', (tester) async {
        final page2 = Completer<ResponseBody>();
        onList = (number) => number == 1 ? page(1) : page2.future;
        await openList(tester);
        expect(requests(ApiEndpoints.orders), 2); // page 2 only once
        await tester.pressBack();
        page2.complete(page(2));
        await tester.runFrames();
        expect(find.byType(ProfileScreen), findsOneWidget);
      });
    });
  });

  group('one order', () {
    testWidgets('shows everything', (tester) async {
      await openOrder(tester);
      expect(find.text('Order #12'), findsOneWidget);
      expect(
        find.text(formatDateTime(DateTime.utc(2026, 12, 12, 12, 41).toLocal())),
        findsOneWidget,
      );
      expect(find.text(AppStrings.statusPlacedInfo), findsOneWidget);
      expect(find.text('2 x Chilli Chicken Bowl'), findsOneWidget);
      expect(find.text('₹360'), findsNWidgets(2)); // the dish, the item total
      expect(find.text('₹20'), findsOneWidget);
      expect(find.text('₹380'), findsOneWidget);
      await tester.scrollUntilVisible(find.text(AppStrings.cashOnDelivery), 99);
      expect(find.textContaining('Flat 12'), findsOneWidget);
      expect(find.text('Asha Verma • +91 98765 43210'), findsOneWidget);
    });

    testWidgets('every status', (tester) async {
      const infos = {
        'placed': (AppStrings.statusPlacedInfo, 1),
        'accepted': (AppStrings.statusAcceptedInfo, 2),
        'preparing': (AppStrings.statusPreparingInfo, 3),
        'on_the_way': (AppStrings.statusOnTheWayInfo, 4),
        'delivered': (AppStrings.statusDeliveredInfo, 5),
        'cancelled': (AppStrings.statusCancelledInfo, 0),
        'eaten': (AppStrings.statusUnknownInfo, 0),
      };
      await openOrder(tester);
      for (final MapEntry(key: status, value: (info, done)) in infos.entries) {
        setStatus(12, status);
        await pullDown(tester);
        expect(find.text(info), findsOneWidget, reason: status);
        expect(
          find.byIcon(Icons.check_circle_rounded),
          findsNWidgets(done),
          reason: status,
        );
        expect(
          find.text(AppStrings.cancelOrder),
          status == 'placed' ? findsOneWidget : findsNothing,
          reason: status,
        );
        // Nothing to pay anymore when it is delivered or cancelled.
        expect(
          find.text(AppStrings.cashOnDelivery, skipOffstage: false),
          const ['delivered', 'cancelled'].contains(status)
              ? findsNothing
              : findsOneWidget,
          reason: status,
        );
      }
    });

    testWidgets('a rejected order shows the reason of the restaurant',
        (tester) async {
      await openOrder(tester);
      expect(find.textContaining(AppStrings.rejectedInfo), findsNothing);

      saved = [
        orderJson(
          status: 'cancelled',
          cancelReason: 'A dish is not available',
        ),
      ];
      await pullDown(tester);

      expect(find.text(AppStrings.statusCancelledInfo), findsOneWidget);
      expect(
        find.text('${AppStrings.rejectedInfo} A dish is not available'),
        findsOneWidget,
      );

      // Cancelled by the user: there is no reason to show.
      saved = [orderJson(status: 'cancelled')];
      await pullDown(tester);
      expect(find.text(AppStrings.statusCancelledInfo), findsOneWidget);
      expect(find.textContaining(AppStrings.rejectedInfo), findsNothing);
    });

    testWidgets('looks for a new status until the order is finished',
        (tester) async {
      await openOrder(tester);
      setStatus(12, 'accepted');
      await tester.pump(const Duration(seconds: 30));
      await tester.runFrames();
      expect(find.text(AppStrings.statusAcceptedInfo), findsOneWidget);

      // Without internet the order stays, and it keeps trying.
      onOrder = (_) => serverProblem();
      await tester.pump(const Duration(seconds: 30));
      await tester.runFrames();
      expect(find.text(AppStrings.statusAcceptedInfo), findsOneWidget);

      onOrder = order;
      setStatus(12, 'delivered');
      await tester.pump(const Duration(seconds: 30));
      await tester.runFrames();
      expect(find.text(AppStrings.statusDeliveredInfo), findsOneWidget);

      final count = requests('/orders/12/');
      await tester.pump(const Duration(minutes: 5));
      await tester.runFrames();
      expect(requests('/orders/12/'), count);
    });

    testWidgets('stops looking when the screen is closed', (tester) async {
      await openOrder(tester);
      await tester.pressBack();
      final count = requests('/orders/12/');
      await tester.pump(const Duration(minutes: 5));
      await tester.runFrames();
      expect(requests('/orders/12/'), count);
    });

    testWidgets('cancel: the list shows it too', (tester) async {
      await openList(tester);
      await tester.tap(row('Wok Express'));
      await tester.runFrames();
      await cancel(tester);
      expect(find.text(AppStrings.orderCancelled), findsOneWidget);
      expect(find.text(AppStrings.statusCancelledInfo), findsOneWidget);
      expect(find.text(AppStrings.cancelOrder), findsNothing);

      await tester.pressBack();
      expect(inRow('Wok Express', AppStrings.statusCancelled), findsOneWidget);
      expect(
        inRow('Pizza Junction', AppStrings.statusDelivered),
        findsOneWidget,
      );
      expect(requests(ApiEndpoints.orders), 1);
    });

    testWidgets('keep the order after all', (tester) async {
      await openOrder(tester);
      await tester.tap(find.text(AppStrings.cancelOrder));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.keepOrder));
      await tester.runFrames();
      expect(requests('/orders/12/cancel/'), 0);
      expect(find.text(AppStrings.statusPlacedInfo), findsOneWidget);
    });

    testWidgets('too late to cancel: shows the real status', (tester) async {
      onCancel = (id) {
        setStatus(id, 'accepted');
        return FakeServer.json(
          {'detail': 'Already accepted.', 'code': 'cannot_cancel'},
          status: 409,
        );
      };
      await openOrder(tester);
      await cancel(tester);
      expect(find.text('Already accepted.'), findsOneWidget);
      expect(find.text(AppStrings.statusAcceptedInfo), findsOneWidget);
      expect(find.text(AppStrings.cancelOrder), findsNothing);
    });

    testWidgets('cancels once, and going back in the meantime is fine',
        (tester) async {
      final answer = Completer<ResponseBody>();
      onCancel = (_) => answer.future;
      await openOrder(tester);
      await cancel(tester);
      final button = tester.widget<SecondaryButton>(
        find.byType(SecondaryButton),
      );
      expect(button.isLoading, isTrue);

      await tester.pressBack();
      answer.complete(FakeServer.json(orderJson(status: 'cancelled')));
      await tester.runFrames();
      expect(find.byType(OrderScreen), findsNothing);
      expect(requests('/orders/12/cancel/'), 1);
    });

    testWidgets('an error can be tried again', (tester) async {
      onOrder = (_) => serverProblem();
      await openOrder(tester);
      expect(find.text('Server problem'), findsOneWidget);
      onOrder = order;
      await tester.tap(find.text(AppStrings.retry));
      await tester.runFrames();
      expect(find.text(AppStrings.statusPlacedInfo), findsOneWidget);
    });

    testWidgets('right after ordering, it says so even without internet',
        (tester) async {
      onOrder = (_) => serverProblem();
      await start(tester);
      unawaited(router(tester).push(AppRoutes.orderPlaced(12)));
      await tester.runFrames();
      expect(find.text(AppStrings.orderPlaced), findsOneWidget);
      expect(find.text('Server problem'), findsOneWidget);
    });

    testWidgets('unknown orders and broken links', (tester) async {
      await openOrder(tester, id: 99);
      expect(find.text('No such order.'), findsOneWidget);
      unawaited(router(tester).push('/orders/abc'));
      await tester.runFrames();
      expect(find.text('No such order.'), findsOneWidget);
    });

    testWidgets('opens the menu', (tester) async {
      await openOrder(tester);
      await tester.scrollAndTap(find.text(AppStrings.menu));
      expect(find.byType(RestaurantDetailScreen), findsOneWidget);
    });

    testWidgets('without a menu when the restaurant is gone', (tester) async {
      saved = [orderJson(restaurantId: null)];
      await openOrder(tester);
      expect(find.text('Wok Express'), findsOneWidget);
      expect(find.text(AppStrings.menu), findsNothing);
    });
  });

  testWidgets('guests log in first', (tester) async {
    await tester.pumpApp(server);
    for (final route in [AppRoutes.orders, AppRoutes.order(12)]) {
      router(tester).go(route);
      await tester.runFrames();
      expect(
        tester.widget<LoginScreen>(find.byType(LoginScreen)).from,
        AppRoutes.profile,
      );
    }
    expect(requests(ApiEndpoints.orders) + requests('/orders/12/'), 0);
  });

  for (final brightness in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('fits a small phone with large letters (${brightness.name})',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      saved = [orderJson(status: 'on_the_way')];
      await start(
        tester,
        brightness: brightness,
        phoneSize: const Size(320, 568),
      );
      unawaited(router(tester).push(AppRoutes.orders));
      await tester.runFrames();
      expect(find.text('₹380'), findsOneWidget);

      unawaited(router(tester).push(AppRoutes.orderPlaced(12)));
      await tester.runFrames();
      await tester.scrollUntilVisible(
        find.text(AppStrings.cashOnDelivery),
        100,
        scrollable: find.descendant(
          of: find.byType(OrderScreen),
          matching: find.byType(Scrollable),
        ),
      );
    });
  }
}
