import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/restaurant/presentation/restaurant_detail_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_list_screen.dart';
import 'package:food/shared/shared.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

typedef Answer = FutureOr<ResponseBody>;

void main() {
  late FakeServer server;

  /// What the server answers to a request for restaurants.
  late Answer Function(Map<String, String> query) onRestaurants;

  setUp(() {
    onRestaurants = (_) => FakeServer.json(pageJson([1, 2]));
    server = FakeServer(
      (request) => switch (request.path) {
        ApiEndpoints.home => FakeServer.json({
            'categories': [categoryJson(name: 'Street Food')],
            'recommended': <Json>[],
            'popular_dishes': <Json>[],
          }),
        ApiEndpoints.categories => FakeServer.json([
            categoryJson(name: 'Street Food'),
          ]),
        ApiEndpoints.restaurants => onRestaurants(request.uri.queryParameters),
        _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
      },
    );
  });

  /// The filters of every request for restaurants, without the paging.
  List<Map<String, String>> sent() => [
        for (final request in server.requests)
          if (request.path == ApiEndpoints.restaurants)
            {...request.uri.queryParameters}
              ..remove('page')
              ..remove('page_size'),
      ];

  /// The page number of every request for restaurants.
  List<String?> pages() => [
        for (final request in server.requests)
          if (request.path == ApiEndpoints.restaurants)
            request.uri.queryParameters['page'],
      ];

  Finder tab(String label) => find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text(label),
      );

  Future<void> openSearch(WidgetTester tester) async {
    await tester.tap(tab(AppStrings.search));
    await tester.runFrames();
  }

  /// The search field of this screen. (Home has one too.)
  final searchField = find.descendant(
    of: find.byType(RestaurantListScreen),
    matching: find.byType(TextFormField),
  );

  final sortButton = find.byType(ActionChip);

  String searchText(WidgetTester tester) =>
      tester.widget<TextFormField>(searchField).controller!.text;

  testWidgets('shows the skeleton, then the restaurants', (tester) async {
    final answer = Completer<ResponseBody>();
    onRestaurants = (_) => answer.future;
    await tester.pumpApp(server);
    await openSearch(tester);
    expect(find.byType(ShimmerRestaurantCard), findsWidgets);

    answer.complete(
      FakeServer.json({
        'count': 2,
        'next': null,
        'previous': null,
        'results': [
          restaurantJson(
            id: 1,
            coverImage: null,
            isOpen: false,
            isPureVeg: true,
            categories: [
              {'id': 1, 'name': 'Noodles', 'slug': 'noodles'},
              {'id': 2, 'name': 'Dimsum', 'slug': 'dimsum'},
            ],
          ),
          restaurantJson(id: 2, name: 'Plain Place', categories: []),
        ],
      }),
    );
    await tester.runFrames();
    expect(find.byType(ShimmerRestaurantCard), findsNothing);

    Finder onCard(String name, String text) => find.descendant(
          of: find.widgetWithText(RestaurantCard, name),
          matching: find.text(text),
        );
    expect(onCard('Wok Express', 'Noodles, Dimsum'), findsOneWidget);
    expect(onCard('Wok Express', '4.5'), findsOneWidget);
    expect(onCard('Wok Express', '20-30 min'), findsOneWidget);
    expect(onCard('Wok Express', '₹20 delivery'), findsOneWidget);
    expect(onCard('Wok Express', AppStrings.closed), findsOneWidget);
    expect(onCard('Wok Express', AppStrings.pureVeg), findsOneWidget);
    expect(onCard('Plain Place', AppStrings.closed), findsNothing);
    expect(onCard('Plain Place', AppStrings.pureVeg), findsNothing);
  });

  testWidgets('closed is black and white; the tag goes on the photo',
      (tester) async {
    onRestaurants = (_) => FakeServer.json({
          'count': 2,
          'next': null,
          'previous': null,
          'results': [
            restaurantJson(
              id: 1,
              name: 'Closed Place',
              coverImage: null,
              isOpen: false,
            ),
            {
              ...restaurantJson(id: 2, name: 'Open Place', coverImage: null),
              'tag': 'Free delivery',
            },
          ],
        });
    await tester.pumpApp(server);
    await openSearch(tester);

    Finder onCard(String name, Finder finder) => find.descendant(
          of: find.widgetWithText(RestaurantCard, name),
          matching: finder,
        );
    expect(onCard('Closed Place', find.byType(ColorFiltered)), findsOneWidget);
    expect(onCard('Open Place', find.byType(ColorFiltered)), findsNothing);
    expect(
      onCard('Open Place', find.widgetWithText(PhotoRibbon, 'Free delivery')),
      findsOneWidget,
    );
    expect(onCard('Closed Place', find.byType(PhotoRibbon)), findsNothing);
  });

  testWidgets('tapping a restaurant opens it, and back keeps the list',
      (tester) async {
    await tester.pumpApp(server);
    await openSearch(tester);
    await tester.tap(find.text(AppStrings.openNow));
    await tester.runFrames();
    await tester.tap(find.text('Restaurant 2'));
    await tester.runFrames();
    expect(
      tester
          .widget<RestaurantDetailScreen>(find.byType(RestaurantDetailScreen))
          .restaurantId,
      2,
    );
    await tester.pressBack();
    expect(find.text('Restaurant 2'), findsOneWidget);
    expect(sent(), [
      <String, String>{},
      {'is_open': 'true'},
    ]); // not loaded again
  });

  group('search', () {
    testWidgets('typing quickly sends one request', (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      for (final text in ['p', 'pi', 'piz', 'pizz', 'pizza']) {
        await tester.enterText(searchField, text);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 250));
      expect(sent(), hasLength(1)); // only 350 ms after the last letter

      await tester.runFrames();
      expect(sent(), [
        <String, String>{},
        {'search': 'pizza'},
      ]);
      expect(searchText(tester), 'pizza');
    });

    testWidgets('the search key does not wait', (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.enterText(searchField, 'pizza');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(milliseconds: 10));
      expect(sent().last, {'search': 'pizza'});
      await tester.runFrames();
      expect(sent(), hasLength(2)); // and not a second time afterwards
    });

    testWidgets('spaces around the text are not sent or removed',
        (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.enterText(searchField, 'wok ');
      await tester.runFrames();
      expect(sent().last, {'search': 'wok'});
      expect(searchText(tester), 'wok '); // the user may type on
    });

    testWidgets('the clear button empties the field', (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      final clear = find.byTooltip(AppStrings.clearSearch);
      expect(clear, findsNothing);

      await tester.enterText(searchField, 'pizza');
      await tester.runFrames();
      await tester.tap(clear);
      await tester.runFrames();
      expect(searchText(tester), '');
      expect(clear, findsNothing);
      expect(sent(), [
        <String, String>{},
        {'search': 'pizza'},
        <String, String>{},
      ]);
    });

    testWidgets('tapping the Search tab again starts over', (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.enterText(searchField, 'pizza');
      await tester.runFrames();
      await openSearch(tester);
      expect(searchText(tester), '');
      expect(sent().last, isEmpty);
    });

    testWidgets('leaving while typing does not pull the user back',
        (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.enterText(searchField, 'pizza');
      await tester.tap(tab(AppStrings.cart));
      await tester.runFrames();
      expect(find.text(AppStrings.cartEmpty), findsOneWidget);

      // The list and the field still agree with each other.
      await openSearch(tester);
      expect(searchText(tester), '');
      expect(sent(), hasLength(1));
    });

    testWidgets('the keyboard stays away when coming back from a restaurant',
        (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.enterText(searchField, 'pizza');
      await tester.runFrames();
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.tap(find.text('Restaurant 1'));
      await tester.runFrames();
      await tester.pressBack();
      expect(find.byType(RestaurantListScreen), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('a restaurant tapped while typing still opens',
        (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.enterText(searchField, 'pizza');
      await tester.tap(find.text('Restaurant 1'));
      await tester.runFrames();
      expect(find.byType(RestaurantDetailScreen), findsOneWidget);
      await tester.pressBack();
      expect(find.byType(RestaurantListScreen), findsOneWidget);
      expect(searchText(tester), '');
    });
  });

  for (final (brightness, textColor) in [
    (ThemeMode.light, AppColors.textPrimaryLight),
    (ThemeMode.dark, AppColors.textPrimaryDark),
  ]) {
    testWidgets('the filters can be read (${brightness.name})', (tester) async {
      await tester.pumpApp(server, brightness: brightness);
      await openSearch(tester);
      for (final label in [AppStrings.sort, AppStrings.openNow]) {
        final text = tester.widget<RichText>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        );
        expect(text.text.style?.color, textColor);
      }
      // The row starts at the left, in line with the search field.
      expect(tester.getTopLeft(sortButton).dx, AppSpacing.lg);
    });
  }

  group('filters', () {
    testWidgets('can be combined, and switched off again', (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.tap(find.text(AppStrings.openNow));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.pureVeg));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.openNow));
      await tester.runFrames();
      expect(sent(), [
        <String, String>{},
        {'is_open': 'true'},
        {'is_open': 'true', 'is_pure_veg': 'true'},
        {'is_pure_veg': 'true'},
      ]);
    });

    testWidgets('keep the text that was typed just before', (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.enterText(searchField, 'pizza');
      await tester.tap(find.text(AppStrings.openNow));
      await tester.runFrames();
      expect(sent(), [
        <String, String>{},
        {'search': 'pizza', 'is_open': 'true'},
      ]);
    });

    testWidgets('a category from Home is a chip that can be removed',
        (tester) async {
      await tester.pumpApp(server);
      await tester.scrollAndTap(find.text('Street Food'));
      expect(sent(), [
        {'category': 'street-food'},
      ]);
      final chip = find.widgetWithText(InputChip, 'Street Food');
      expect(chip, findsOneWidget);

      await tester.tap(
        find.descendant(of: chip, matching: find.byType(Icon)),
      );
      await tester.runFrames();
      expect(chip, findsNothing);
      expect(sent().last, isEmpty);

      // The same category a second time.
      await tester.tap(tab(AppStrings.home));
      await tester.runFrames();
      await tester.scrollAndTap(find.text('Street Food').first);
      expect(chip, findsOneWidget);
      expect(sent().last, {'category': 'street-food'});
    });

    testWidgets('sort', (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.tap(sortButton);
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.sortRating));
      await tester.runFrames();
      expect(sent().last, {'ordering': '-rating'});
      // The sheet is closed, and the button shows the choice.
      expect(find.text(AppStrings.sortBy), findsNothing);
      expect(
        find.descendant(
          of: sortButton,
          matching: find.text(AppStrings.sortRating),
        ),
        findsOneWidget,
      );

      await tester.tap(sortButton);
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.sortStandard));
      await tester.runFrames();
      expect(sent().last, isEmpty);
    });

    testWidgets('closing the sort sheet changes nothing', (tester) async {
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.tap(sortButton);
      await tester.runFrames();
      // The sheet covers the bottom navigation bar.
      expect(tab(AppStrings.cart).hitTestable(), findsNothing);
      await tester.pressBack();
      expect(find.text(AppStrings.sortBy), findsNothing);
      expect(find.byType(RestaurantListScreen), findsOneWidget);
      expect(sent(), hasLength(1));
    });
  });

  group('infinite scroll', () {
    /// Three pages of four restaurants: 1-4, 5-8 and 9-12.
    Answer threePages(Map<String, String> query) {
      final page = int.parse(query['page']!);
      return FakeServer.json(
        pageJson(
          [for (var i = 1; i <= 4; i++) (page - 1) * 4 + i],
          count: 12,
          hasMore: page < 3,
        ),
      );
    }

    Finder list() => find.descendant(
          of: find.byType(RestaurantListScreen),
          matching: find.byType(ListView),
        );

    testWidgets('loads every page once, near the end', (tester) async {
      onRestaurants = threePages;
      await tester.pumpApp(server);
      await openSearch(tester);
      expect(pages(), ['1']); // the end is not near yet

      for (var i = 0; i < 12; i++) {
        await tester.drag(list(), const Offset(0, -400));
        await tester.runFrames();
      }
      expect(find.text('Restaurant 12'), findsOneWidget);
      expect(pages(), ['1', '2', '3']);
      expect(
        find.descendant(
          of: find.byType(RestaurantListScreen),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsNothing,
      );
    });

    testWidgets('a page that does not fill the screen loads the next one',
        (tester) async {
      onRestaurants = (query) => FakeServer.json(
            query['page'] == '1'
                ? pageJson([1], count: 2, hasMore: true)
                : pageJson([2], count: 2),
          );
      await tester.pumpApp(server);
      await openSearch(tester);
      expect(find.text('Restaurant 2'), findsOneWidget);
      expect(pages(), ['1', '2']);
    });

    testWidgets('a failed page shows Retry and does not repeat by itself',
        (tester) async {
      var isBroken = true;
      onRestaurants = (query) => switch (query['page']) {
            '1' => FakeServer.json(pageJson([1], count: 2, hasMore: true)),
            _ when isBroken =>
              FakeServer.json({'detail': 'Server problem'}, status: 500),
            _ => FakeServer.json(pageJson([2], count: 2)),
          };
      await tester.pumpApp(server);
      await openSearch(tester);
      expect(find.text('Restaurant 1'), findsOneWidget);
      expect(find.text('Server problem'), findsOneWidget);
      await tester.runFrames();
      expect(pages(), ['1', '2']);

      isBroken = false;
      await tester.scrollAndTap(find.text(AppStrings.retry));
      expect(find.text('Restaurant 2'), findsOneWidget);
      expect(pages(), ['1', '2', '2']);
    });
  });

  group('nothing to show', () {
    testWidgets('nothing matches: Clear filters shows everything, same order',
        (tester) async {
      onRestaurants = (query) => FakeServer.json(
            pageJson(query.containsKey('search') ? [] : [1, 2]),
          );
      await tester.pumpApp(server);
      await openSearch(tester);
      await tester.tap(sortButton);
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.sortName));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.pureVeg));
      await tester.enterText(searchField, 'zzz');
      await tester.runFrames();
      expect(find.text(AppStrings.noRestaurants), findsOneWidget);

      await tester.tap(find.text(AppStrings.clearFilters));
      await tester.runFrames();
      expect(find.text('Restaurant 1'), findsOneWidget);
      expect(searchText(tester), '');
      expect(sent().last, {'ordering': 'name'});
    });

    testWidgets('no restaurants at all: there is nothing to clear',
        (tester) async {
      onRestaurants = (_) => FakeServer.json(pageJson([]));
      await tester.pumpApp(server);
      await openSearch(tester);
      expect(find.text(AppStrings.noRestaurants), findsOneWidget);
      expect(find.text(AppStrings.clearFilters), findsNothing);
    });

    testWidgets('error: shows the message, and Retry works', (tester) async {
      onRestaurants =
          (_) => FakeServer.json({'detail': 'Server problem'}, status: 500);
      await tester.pumpApp(server);
      await openSearch(tester);
      expect(find.text('Server problem'), findsOneWidget);

      onRestaurants = (_) => FakeServer.json(pageJson([1]));
      await tester.tap(find.text(AppStrings.retry));
      await tester.runFrames();
      expect(find.text('Restaurant 1'), findsOneWidget);
    });
  });

  testWidgets('pull to refresh; when it fails the list stays', (tester) async {
    await tester.pumpApp(server);
    await openSearch(tester);
    onRestaurants = (_) => FakeServer.json(pageJson([7]));
    await tester.drag(find.text('Restaurant 1'), const Offset(0, 400));
    await tester.runFrames();
    expect(find.text('Restaurant 7'), findsOneWidget);
    expect(find.text('Restaurant 1'), findsNothing);

    onRestaurants =
        (_) => FakeServer.json({'detail': 'Server problem'}, status: 500);
    await tester.drag(find.text('Restaurant 7'), const Offset(0, 400));
    await tester.runFrames();
    expect(find.text('Restaurant 7'), findsOneWidget);
    expect(find.text('Server problem'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // the message goes away
  });

  for (final brightness in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('fits a small phone with large text (${brightness.name})',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      onRestaurants = (_) => FakeServer.json({
            'count': 1,
            'next': null,
            'previous': null,
            'results': [
              restaurantJson(
                name: 'A Restaurant With A Very Long Name Indeed',
                isOpen: false,
                isPureVeg: true,
              ),
            ],
          });
      await tester.pumpApp(
        server,
        brightness: brightness,
        phoneSize: const Size(320, 640),
      );
      await openSearch(tester);
      expect(find.byType(RestaurantCard), findsOneWidget);
      await tester.tap(sortButton);
      await tester.runFrames();
      expect(find.text(AppStrings.sortBy), findsOneWidget);
    });
  }
}
