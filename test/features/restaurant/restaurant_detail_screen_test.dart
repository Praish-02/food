import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/app/routes.dart';
import 'package:food/core/core.dart';
import 'package:food/features/home/presentation/home_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_detail_screen.dart';
import 'package:food/features/restaurant/presentation/widgets/closed_banner.dart';
import 'package:food/features/restaurant/presentation/widgets/restaurant_app_bar.dart';
import 'package:food/features/restaurant/presentation/widgets/restaurant_detail_skeleton.dart';
import 'package:food/features/restaurant/presentation/widgets/restaurant_info.dart';
import 'package:food/shared/shared.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeServer server;

  /// What the server answers when a restaurant is opened.
  late FutureOr<ResponseBody> Function() onRestaurant;

  setUp(() {
    onRestaurant = () => FakeServer.json(restaurantDetailJson());
    server = FakeServer(
      (request) => request.path == ApiEndpoints.restaurant(3)
          ? onRestaurant()
          : FakeServer.json(homeJson()),
    );
  });

  /// Starts the app and opens restaurant 3 on top of Home.
  Future<void> open(
    WidgetTester tester, {
    ThemeMode? brightness,
    // Higher than a real phone, so that the whole menu is built.
    Size phoneSize = const Size(412, 2000),
  }) async {
    await tester.pumpApp(server, brightness: brightness, phoneSize: phoneSize);
    unawaited(
      GoRouter.of(tester.element(find.byType(HomeScreen)))
          .push(AppRoutes.restaurant(3)),
    );
    await tester.runFrames();
  }

  Finder dish(String name) => find.widgetWithText(MenuItemRow, name);
  Finder greyCover() => find.descendant(
        of: find.byType(RestaurantAppBar),
        matching: find.byType(ColorFiltered),
      );
  Finder onDish(String name, Finder finder) =>
      find.descendant(of: dish(name), matching: finder);

  /// Whether the ADD button of a dish does something.
  bool canAdd(WidgetTester tester, String name) =>
      tester
          .widget<InkWell>(
            find.ancestor(
              of: onDish(name, find.text(AppStrings.addToCart)),
              matching: find.byType(InkWell),
            ),
          )
          .onTap !=
      null;

  testWidgets('shows the skeleton, then the restaurant', (tester) async {
    final answer = Completer<ResponseBody>();
    onRestaurant = () => answer.future;
    await open(tester);
    expect(find.byType(RestaurantDetailSkeleton), findsOneWidget);
    expect(find.byTooltip(AppStrings.back), findsOneWidget); // can leave

    answer.complete(
      FakeServer.json({...restaurantDetailJson(), 'is_pure_veg': true}),
    );
    await tester.runFrames();
    expect(find.byType(RestaurantDetailSkeleton), findsNothing);
    expect(
      find.descendant(
        of: find.byType(RestaurantInfo),
        matching: find.text('Wok Express'),
      ),
      findsOneWidget,
    );
    expect(find.text('Noodles'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('120 ratings'), findsOneWidget);
    expect(find.text('20-30 min'), findsOneWidget);
    expect(find.text('₹20 delivery'), findsOneWidget);
    expect(find.text('Minimum order ₹100'), findsOneWidget);
    expect(find.text('Obra'), findsOneWidget);
    expect(find.text(AppStrings.pureVeg), findsOneWidget);
    expect(find.text(AppStrings.openNow), findsOneWidget);
    expect(find.byType(ClosedBanner), findsNothing);
  });

  testWidgets('what Django does not know is left out', (tester) async {
    onRestaurant = () => FakeServer.json({
          ...restaurantDetailJson(),
          'cover_image': null,
          'categories': <Json>[],
          'rating': '0.0',
          'rating_count': 0,
          'min_order_amount': '0.00',
          'area': '',
        });
    await open(tester);
    expect(find.text(AppStrings.newRestaurant), findsOneWidget);
    expect(find.textContaining(AppStrings.ratings), findsNothing);
    expect(find.textContaining(AppStrings.minimumOrder), findsNothing);
    expect(find.byIcon(Icons.location_on_outlined), findsNothing);
    expect(find.text(AppStrings.pureVeg), findsNothing);
  });

  group('menu', () {
    testWidgets("is grouped by section, in Django's order", (tester) async {
      onRestaurant = () => FakeServer.json(
            restaurantDetailJson(
              menu: [
                menuItemJson(id: 1, name: 'Momos', section: 'Starters'),
                menuItemJson(id: 2, name: 'Noodle Bowl', section: 'Mains'),
                menuItemJson(id: 3, name: 'Spring Roll', section: 'Starters'),
              ],
            ),
          );
      await open(tester);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      final order = ['Starters', 'Momos', 'Spring Roll', 'Mains', 'Noodle Bowl'];
      for (final text in order) {
        expect(find.text(text), findsOneWidget);
      }
      final positions = order.map(top).toList();
      expect(positions, [...positions]..sort());
    });

    testWidgets('each section title has its own colour, also with "Veg only"',
        (tester) async {
      onRestaurant = () => FakeServer.json(
            restaurantDetailJson(
              menu: [
                menuItemJson(id: 1, name: 'Momos', section: 'Starters'),
                menuItemJson(id: 2, name: 'Paneer', section: 'Mains', isVeg: true),
                menuItemJson(id: 3, name: 'Kulfi', section: 'Desserts', isVeg: true),
              ],
            ),
          );
      await open(tester);
      Color? colorOf(String title) =>
          tester.widget<Text>(find.text(title)).style?.color;
      final mains = colorOf('Mains');
      expect(colorOf('Starters'), isNot(mains));
      expect(colorOf('Desserts'), isNot(mains));
      // On the right of the screen.
      expect(tester.getRect(find.text('Mains')).left, greaterThan(412 / 2));

      await tester.tap(find.text(AppStrings.vegOnly));
      await tester.runFrames();
      expect(find.text('Starters'), findsNothing);
      expect(colorOf('Mains'), mains);
    });

    testWidgets('dishes go from edge to edge, with only a line between them',
        (tester) async {
      onRestaurant = () => FakeServer.json(
            restaurantDetailJson(
              menu: [
                menuItemJson(id: 1, name: 'Momos', section: 'Starters'),
                menuItemJson(id: 2, name: 'Spring Roll', section: 'Starters'),
                menuItemJson(id: 3, name: 'Noodle Bowl', section: 'Mains'),
              ],
            ),
          );
      await open(tester);
      final first = tester.getRect(dish('Momos'));
      final second = tester.getRect(dish('Spring Roll'));
      expect(first.left, 0);
      expect(first.width, 412);
      expect(first.height, greaterThanOrEqualTo(AppSpacing.menuRowMinHeight));
      // The same section: no gap, only the line.
      expect(second.top - first.bottom, 1);
      // The next section follows after a small gap.
      expect(
        tester.getTopLeft(find.text('Mains')).dy - second.bottom,
        lessThan(AppSpacing.xxxl),
      );
    });

    testWidgets('a dish has the veg mark top left, ADD on its picture',
        (tester) async {
      await open(tester);
      const name = 'Chilli Chicken Bowl';
      final row = tester.getRect(dish(name));
      final pictureLeft =
          row.right - AppSpacing.lg - AppSpacing.menuRowPictureWidth;
      // The text on the left, ADD on the picture on the right.
      expect(
        tester.getRect(onDish(name, find.text(name))).right,
        lessThanOrEqualTo(pictureLeft),
      );
      final add = tester.getRect(
        onDish(name, find.text(AppStrings.addToCart)),
      );
      expect(add.left, greaterThan(pictureLeft));
      expect(add.right, lessThan(row.right - AppSpacing.lg));
      expect(add.bottom, lessThan(row.bottom));
      expect(add.bottom, greaterThan(row.center.dy));
      // The veg mark in the top-left corner of the dish, above its name.
      final veg = tester.getRect(onDish(name, find.byType(VegIndicator)));
      expect(veg.left, row.left + AppSpacing.lg);
      expect(veg.top, row.top + AppSpacing.md);
      expect(
        veg.bottom,
        lessThan(tester.getTopLeft(onDish(name, find.text(name))).dy),
      );
    });

    testWidgets('a dish shows everything, and can be added',
        (tester) async {
      await open(tester);
      const name = 'Chilli Chicken Bowl';
      expect(onDish(name, find.text('₹180')), findsOneWidget);
      expect(
        onDish(name, find.text('Chilli chicken over fried rice.')),
        findsOneWidget,
      );
      expect(
        onDish(name, find.textContaining(AppStrings.bestseller)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<VegIndicator>(onDish(name, find.byType(VegIndicator)))
            .isVeg,
        isFalse,
      );
      expect(onDish(name, find.text(AppStrings.soldOut)), findsNothing);
      // Screen readers get a separate button, not one long text.
      expect(find.bySemanticsLabel(AppStrings.addToCart), findsOneWidget);

      await tester.tap(onDish(name, find.text(AppStrings.addToCart)));
      await tester.runFrames();
      expect(onDish(name, find.text('1')), findsOneWidget);
    });

    testWidgets('a sold-out dish cannot be added, the others can',
        (tester) async {
      onRestaurant = () => FakeServer.json(
            restaurantDetailJson(
              menu: [
                menuItemJson(id: 1, name: 'Momos'),
                menuItemJson(id: 2, name: 'Spring Roll', isAvailable: false),
              ],
            ),
          );
      await open(tester);
      expect(
        onDish('Spring Roll', find.text(AppStrings.soldOut)),
        findsOneWidget,
      );
      expect(canAdd(tester, 'Spring Roll'), isFalse);
      expect(canAdd(tester, 'Momos'), isTrue);

      await tester.tap(onDish('Spring Roll', find.text(AppStrings.addToCart)));
      await tester.runFrames();
      expect(find.text(AppStrings.viewCart), findsNothing);
    });

    testWidgets('a closed restaurant explains why nothing can be added',
        (tester) async {
      onRestaurant =
          () => FakeServer.json(restaurantDetailJson(isOpen: false));
      await open(tester);
      expect(find.text(AppStrings.closed), findsOneWidget);
      expect(find.text(AppStrings.openNow), findsNothing);
      expect(find.text(AppStrings.closedMessage).hitTestable(), findsOneWidget);
      expect(canAdd(tester, 'Chilli Chicken Bowl'), isFalse);
      // Closed is not the same as sold out.
      expect(find.text(AppStrings.soldOut), findsNothing);
      expect(greyCover(), findsOneWidget);
    });

    testWidgets('the tags from the admin panel: on the cover and a dish',
        (tester) async {
      onRestaurant = () => FakeServer.json({
            ...restaurantDetailJson(
              menu: [
                {
                  ...menuItemJson(id: 1, name: 'Momos'),
                  'tag': "Chef's special",
                },
                menuItemJson(id: 2, name: 'Spring Roll'),
              ],
            ),
            'tag': 'Free delivery',
          });
      await open(tester);
      expect(find.widgetWithText(PhotoRibbon, 'Free delivery'), findsOneWidget);
      expect(
        onDish('Momos', find.widgetWithText(PhotoTagLabel, "Chef's special")),
        findsOneWidget,
      );
      expect(onDish('Spring Roll', find.byType(PhotoTagLabel)), findsNothing);
      expect(greyCover(), findsNothing); // open: in colour
    });

    testWidgets('"Veg only" hides the rest and sends nothing',
        (tester) async {
      onRestaurant = () => FakeServer.json(
            restaurantDetailJson(
              menu: [
                menuItemJson(id: 1, name: 'Paneer', isVeg: true),
                menuItemJson(id: 2, name: 'Chicken', section: 'Non-veg'),
              ],
            ),
          );
      await open(tester);
      final requests = server.requests.length;
      await tester.tap(find.text(AppStrings.vegOnly));
      await tester.runFrames();
      expect(dish('Paneer'), findsOneWidget);
      expect(dish('Chicken'), findsNothing);
      expect(find.text('Non-veg'), findsNothing); // no empty section

      await tester.tap(find.text(AppStrings.vegOnly));
      await tester.runFrames();
      expect(dish('Chicken'), findsOneWidget);
      expect(server.requests, hasLength(requests));
    });

    testWidgets('"Veg only" is not there when it would do nothing',
        (tester) async {
      onRestaurant = () => FakeServer.json(
            restaurantDetailJson(menu: [menuItemJson(isVeg: true)]),
          );
      await open(tester);
      expect(find.text(AppStrings.vegOnly), findsNothing);
    });

    testWidgets('can be empty', (tester) async {
      onRestaurant = () => FakeServer.json(restaurantDetailJson(menu: []));
      await open(tester);
      expect(find.text(AppStrings.menuEmpty), findsOneWidget);
    });
  });

  group('errors', () {
    testWidgets('show the message, and Retry works', (tester) async {
      onRestaurant =
          () => FakeServer.json({'detail': 'Server problem'}, status: 500);
      await open(tester);
      expect(find.text('Server problem'), findsOneWidget);

      onRestaurant = () => FakeServer.json(restaurantDetailJson());
      await tester.tap(find.text(AppStrings.retry));
      await tester.runFrames();
      expect(dish('Chilli Chicken Bowl'), findsOneWidget);
    });

    testWidgets('a restaurant that does not exist offers Back',
        (tester) async {
      onRestaurant =
          () => FakeServer.json({'detail': 'Not found.'}, status: 404);
      await open(tester);
      expect(find.text(AppStrings.restaurantNotFound), findsOneWidget);
      expect(find.text(AppStrings.retry), findsNothing);
      await tester.tap(find.text(AppStrings.back));
      await tester.runFrames();
      expect(find.byType(RestaurantDetailScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  testWidgets('the arrow goes to Home when there is no previous screen',
      (tester) async {
    await tester.pumpApp(server);
    // go() instead of push(): like opening the app with a link.
    GoRouter.of(tester.element(find.byType(HomeScreen)))
        .go(AppRoutes.restaurant(3));
    await tester.runFrames();
    expect(find.byType(HomeScreen), findsNothing);
    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.runFrames();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the name moves to the bar at the top while scrolling',
      (tester) async {
    onRestaurant = () => FakeServer.json(
          restaurantDetailJson(
            menu: [
              for (var i = 1; i <= 20; i++) menuItemJson(id: i, name: 'Dish $i'),
            ],
          ),
        );
    await open(tester, phoneSize: const Size(412, 915));
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.byType(SliverAppBar),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(opacity(), 0);
    // A long menu is only built where the user is.
    expect(dish('Dish 1'), findsOneWidget);
    expect(dish('Dish 20'), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.runFrames();
    expect(opacity(), 1);
    expect(find.byTooltip(AppStrings.back).hitTestable(), findsOneWidget);
  });

  for (final (brightness, phoneSize) in [
    (ThemeMode.light, const Size(320, 640)),
    (ThemeMode.dark, const Size(320, 640)),
    (ThemeMode.light, const Size(700, 900)),
  ]) {
    testWidgets(
        'fits a ${phoneSize.width.toInt()} wide phone with large text '
        '(${brightness.name})', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      onRestaurant = () => FakeServer.json({
            ...restaurantDetailJson(
              isOpen: false,
              menu: [
                menuItemJson(
                  name: 'A Dish With A Very Long Name That Goes On And On',
                  image: 'http://test/media/dish.jpg',
                  isVeg: true,
                  isAvailable: false,
                ),
                menuItemJson(id: 2, price: '1234.50'),
              ],
            ),
            'name': 'A Restaurant With A Very Long Name Indeed',
            'is_pure_veg': true,
          });
      await open(tester, brightness: brightness, phoneSize: phoneSize);
      expect(find.byType(ClosedBanner), findsOneWidget);
      for (var i = 0; i < 8; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
        await tester.runFrames();
      }
      expect(dish('Chilli Chicken Bowl'), findsOneWidget);
    });
  }
}
