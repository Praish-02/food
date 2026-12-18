import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/home/presentation/widgets/category_tile.dart';
import 'package:food/features/home/presentation/widgets/home_header.dart';
import 'package:food/features/home/presentation/widgets/home_skeleton.dart';
import 'package:food/features/home/presentation/widgets/popular_dish_card.dart';
import 'package:food/features/home/presentation/widgets/recommended_card.dart';
import 'package:food/shared/shared.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  Json home({
    List<Json> categories = const [],
    List<Json> recommended = const [],
    List<Json> popularDishes = const [],
  }) =>
      {
        'categories': categories,
        'recommended': recommended,
        'popular_dishes': popularDishes,
      };

  // The name is also on the recommended card, so look at the tile.
  final noodles = find.widgetWithText(CategoryTile, 'Noodles');

  final fullHome = home(
    categories: [categoryJson()],
    recommended: [restaurantJson(coverImage: null)],
    popularDishes: [popularDishJson()],
  );

  testWidgets('loading: shows the skeleton', (tester) async {
    final answer = Completer<ResponseBody>();
    await tester.pumpApp(FakeServer((_) => answer.future));
    expect(find.byType(HomeSkeleton), findsOneWidget);
    expect(find.text('Hello, Guest'), findsOneWidget); // already usable

    answer.complete(FakeServer.json(fullHome));
    await tester.runFrames();
    expect(find.byType(HomeSkeleton), findsNothing);
    expect(noodles, findsOneWidget);
  });

  testWidgets('the header: the heading, the search bar and the bell',
      (tester) async {
    await tester.pumpApp(FakeServer((_) => FakeServer.json(fullHome)));
    expect(find.text(AppStrings.homeTitle, findRichText: true), findsOneWidget);
    expect(find.text(AppStrings.searchHint), findsOneWidget);
    expect(find.byTooltip(AppStrings.offersAndNews), findsOneWidget);
    // "All" first, then the categories.
    expect(find.byType(CategoryTile), findsNWidgets(2));
    expect(
      tester.getCenter(find.text(AppStrings.all)).dx,
      lessThan(tester.getCenter(noodles).dx),
    );
  });

  testWidgets('data: shows all three sections', (tester) async {
    await tester.pumpApp(FakeServer((_) => FakeServer.json(fullHome)));
    expect(noodles, findsOneWidget);
    // the recommended card
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('20-30 min'), findsOneWidget);
    expect(find.text('₹20 delivery'), findsOneWidget);
    expect(find.text(AppStrings.closed), findsNothing);
    // the popular dish
    expect(find.text('Chilli Chicken Bowl'), findsOneWidget);
    expect(find.text('₹180'), findsOneWidget);
    // once on the card, once below the dish
    expect(find.text('Wok Express'), findsNWidgets(2));
  });

  testWidgets('a closed, unrated restaurant with free delivery',
      (tester) async {
    final restaurant = {
      ...restaurantJson(coverImage: null, categories: [], isOpen: false),
      'rating': '0.0',
      'delivery_fee': '0.00',
    };
    await tester.pumpApp(
      FakeServer((_) => FakeServer.json(home(recommended: [restaurant]))),
    );
    expect(find.text(AppStrings.closed), findsOneWidget);
    expect(find.text(AppStrings.newRestaurant), findsOneWidget);
    expect(find.text(AppStrings.freeDelivery), findsOneWidget);
  });

  testWidgets('sections without data are hidden', (tester) async {
    await tester.pumpApp(
      FakeServer((_) => FakeServer.json(home(categories: [categoryJson()]))),
    );
    expect(noodles, findsOneWidget);
    expect(find.text(AppStrings.recommended), findsNothing);
    expect(find.text(AppStrings.popularDishes), findsNothing);
  });

  testWidgets('no data at all shows the empty state', (tester) async {
    await tester.pumpApp(FakeServer((_) => FakeServer.json(home())));
    expect(find.text(AppStrings.homeEmpty), findsOneWidget);
  });

  testWidgets('error: shows the message, and Retry works', (tester) async {
    final server = FakeServer(
      (_) => FakeServer.json({'detail': 'Server problem'}, status: 500),
    );
    await tester.pumpApp(server);
    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.text('Server problem'), findsOneWidget);

    server.onRequest = (_) => FakeServer.json(fullHome);
    await tester.scrollAndTap(find.text(AppStrings.retry));
    expect(find.byType(ErrorState), findsNothing);
    expect(noodles, findsOneWidget);
  });

  testWidgets("the host's Bad Gateway page: the server isn't answering",
      (tester) async {
    await tester.pumpApp(
      FakeServer(
        (_) => ResponseBody.fromString(
          '<html><body>Bad Gateway</body></html>',
          502,
          headers: {
            Headers.contentTypeHeader: ['text/html'],
          },
        ),
      ),
    );
    expect(find.text(AppStrings.serverUnavailableTitle), findsOneWidget);
    expect(find.text(AppStrings.serverUnavailable(502)), findsOneWidget);
    expect(find.textContaining('Bad Gateway'), findsNothing);
    expect(find.text(AppStrings.retry), findsOneWidget);
  });

  testWidgets('no internet: a connection problem', (tester) async {
    await tester.pumpApp(
      FakeServer((_) => throw const SocketException('offline')),
    );
    expect(find.text(AppStrings.connectionProblem), findsOneWidget);
    expect(find.textContaining('internet'), findsOneWidget);
    expect(find.text(AppStrings.somethingWentWrong), findsNothing);
  });

  testWidgets('a failed pull to refresh keeps the content', (tester) async {
    final server = FakeServer((_) => FakeServer.json(fullHome));
    await tester.pumpApp(server);
    server.onRequest =
        (_) => FakeServer.json({'detail': 'Server problem'}, status: 500);

    await tester.fling(
      find.byType(HomeHeader),
      const Offset(0, 400),
      1000,
    );
    await tester.runFrames();
    expect(server.requests, hasLength(2));
    expect(noodles, findsOneWidget);
    expect(find.text('Server problem'), findsOneWidget); // in the snackbar
  });

  testWidgets('popular dishes: as wide as the page, one below the other',
      (tester) async {
    await tester.pumpApp(
      FakeServer(
        (_) => FakeServer.json(
          home(
            popularDishes: [
              {
                ...popularDishJson(),
                'name': 'A dish with a name that is far too long ' * 2,
                'tag': 'Free delivery',
              },
              {...popularDishJson(), 'id': 12, 'is_bestseller': false},
            ],
          ),
        ),
      ),
    );
    final cards = find.byType(PopularDishCard);
    expect(cards, findsNWidgets(2));
    expect(find.byTooltip(AppStrings.addToCart), findsNWidgets(2));
    // The same margins as the restaurant cards.
    expect(tester.getSize(cards.first).width, 412 - 2 * AppSpacing.cardMargin);
    expect(
      tester.getTopLeft(cards.last).dy,
      greaterThan(tester.getBottomLeft(cards.first).dy),
    );
    // The tag from the admin panel, on the photo of the first one only.
    expect(
      find.descendant(
        of: cards.first,
        matching: find.widgetWithText(PhotoRibbon, 'Free delivery'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: cards.last, matching: find.byType(PhotoRibbon)),
      findsNothing,
    );
  });

  testWidgets('recommended: the tag as a label, closed is black and white',
      (tester) async {
    await tester.pumpApp(
      FakeServer(
        (_) => FakeServer.json(
          home(
            recommended: [
              {...restaurantJson(coverImage: null), 'tag': '20% off'},
              restaurantJson(
                id: 4,
                name: 'Pizza Point',
                coverImage: null,
                isOpen: false,
              ),
            ],
          ),
        ),
      ),
    );
    Finder onCard(String name, Finder finder) => find.descendant(
          of: find.widgetWithText(RecommendedCard, name),
          matching: finder,
        );
    expect(
      onCard('Wok Express', find.widgetWithText(PhotoTagLabel, '20% off')),
      findsOneWidget,
    );
    expect(onCard('Wok Express', find.byType(ColorFiltered)), findsNothing);
    expect(onCard('Pizza Point', find.byType(ColorFiltered)), findsOneWidget);
    expect(onCard('Pizza Point', find.byType(PhotoTagLabel)), findsNothing);
  });

  // An overflow makes a test fail, so these only need to build the screen.
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('fits a small phone with large text (${mode.name})',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final longName = 'A restaurant with a very long name indeed ' * 2;
      await tester.pumpApp(
        FakeServer(
          (_) => FakeServer.json(
            home(
              categories: [categoryJson(name: 'South Indian Breakfast')],
              recommended: [
                {
                  ...restaurantJson(name: longName, coverImage: null),
                  'tag': 'Free delivery above ₹199',
                },
              ],
              popularDishes: [
                {...popularDishJson(), 'tag': 'Free delivery above ₹199'},
              ],
            ),
          ),
        ),
        brightness: mode,
        phoneSize: const Size(320, 568),
      );
      await tester.scrollUntilVisible(find.text('₹180'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
    });
  }
}
