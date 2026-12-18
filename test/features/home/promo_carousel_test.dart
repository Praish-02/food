import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/catalog/data/restaurant_query.dart';
import 'package:food/features/home/presentation/home_screen.dart';
import 'package:food/features/home/presentation/widgets/promo_carousel.dart';
import 'package:food/features/notifications/presentation/offers_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_detail_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_list_screen.dart';
import 'package:food/shared/shared.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  Json banner(
    int id, {
    String target = 'none',
    int? restaurant,
    String? category,
    String cta = '',
  }) =>
      {
        'id': id,
        'title': 'Banner $id',
        'subtitle': 'Line $id',
        'image': null,
        'cta_text': cta,
        'target': target,
        'restaurant': restaurant,
        'category': category,
      };

  FakeServer serverWith(List<Json> banners) => FakeServer(
        (request) => switch (request.path) {
          ApiEndpoints.home => FakeServer.json({
              'banners': banners,
              'categories': [categoryJson()],
              'recommended': [restaurantJson(coverImage: null)],
              'popular_dishes': [popularDishJson()],
            }),
          ApiEndpoints.restaurants => FakeServer.json(pageJson([1])),
          _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
        },
      );

  RestaurantQuery query(WidgetTester tester) => tester
      .widget<RestaurantListScreen>(find.byType(RestaurantListScreen))
      .query;

  final threeBanners = [
    banner(1, target: 'restaurants', cta: 'Order now'),
    banner(2),
    banner(3),
  ];

  testWidgets('shows the banners from the server, the button and the dots',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpApp(serverWith(threeBanners));

    expect(find.byType(PromoCarousel), findsOneWidget);
    expect(find.text('Banner 1'), findsOneWidget);
    expect(find.text('Line 1'), findsOneWidget);
    expect(find.text('Order now'), findsOneWidget);
    expect(find.bySemanticsLabel(AppStrings.bannerPosition(1, 3)),
        findsOneWidget);
    // Not the app's own welcome.
    expect(find.byType(WelcomeBannerCard), findsNothing);
    expect(find.text(AppStrings.homeTitle), findsNothing);
    semantics.dispose();
  });

  testWidgets('a banner that opens nothing has no button', (tester) async {
    await tester.pumpApp(serverWith([banner(1, cta: 'Order now')]));
    expect(find.text('Banner 1'), findsOneWidget);
    expect(find.text('Order now'), findsNothing);
  });

  testWidgets('moves on by itself, and waits while a finger is on it',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpApp(serverWith(threeBanners));

    await tester.pump(const Duration(seconds: 4));
    await tester.runFrames();
    expect(find.text('Banner 2'), findsOneWidget);
    expect(find.text('Banner 1'), findsNothing);
    expect(find.bySemanticsLabel(AppStrings.bannerPosition(2, 3)),
        findsOneWidget);

    // A finger on it: it stays.
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Banner 2')),
    );
    await tester.pump(const Duration(seconds: 10));
    await tester.runFrames();
    expect(find.text('Banner 2'), findsOneWidget);

    // Let go: a full 4 seconds later it moves on.
    await finger.up();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Banner 2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.runFrames();
    expect(find.text('Banner 3'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('can be swiped, and goes round from the last to the first',
      (tester) async {
    await tester.pumpApp(serverWith(threeBanners));
    for (final next in ['Banner 2', 'Banner 3', 'Banner 1']) {
      await tester.fling(
        find.byType(PromoCarousel),
        const Offset(-300, 0),
        1000,
      );
      await tester.runFrames();
      expect(find.text(next), findsOneWidget);
    }
  });

  testWidgets("doesn't move when the phone's animations are off",
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpApp(serverWith(threeBanners));
    await tester.pump(const Duration(seconds: 9));
    await tester.runFrames();
    expect(find.text('Banner 1'), findsOneWidget);
  });

  testWidgets('one banner: no dots, and it stays', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpApp(serverWith([banner(1)]));
    expect(find.bySemanticsLabel(AppStrings.bannerPosition(1, 1)),
        findsNothing);

    await tester.fling(
      find.byType(PromoCarousel),
      const Offset(-300, 0),
      1000,
    );
    await tester.pump(const Duration(seconds: 9));
    await tester.runFrames();
    expect(find.text('Banner 1'), findsOneWidget);
    semantics.dispose();
  });

  group('a tap on a banner opens', () {
    Future<void> tapBanner(WidgetTester tester, Json json) async {
      await tester.pumpApp(serverWith([json]));
      await tester.tap(find.text('Banner 1'));
      await tester.runFrames();
    }

    testWidgets('its restaurant, and back returns', (tester) async {
      await tapBanner(tester, banner(1, target: 'restaurant', restaurant: 3));
      final detail = tester.widget<RestaurantDetailScreen>(
        find.byType(RestaurantDetailScreen),
      );
      expect(detail.restaurantId, 3);
      await tester.pressBack();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Banner 1'), findsOneWidget);
    });

    testWidgets('the restaurants of its category', (tester) async {
      await tapBanner(
        tester,
        banner(1, target: 'category', category: 'noodles'),
      );
      expect(query(tester), const RestaurantQuery(categorySlug: 'noodles'));
    });

    testWidgets('all restaurants', (tester) async {
      await tapBanner(tester, banner(1, target: 'restaurants'));
      expect(query(tester), const RestaurantQuery());
    });

    testWidgets('the offers', (tester) async {
      await tapBanner(tester, banner(1, target: 'offers'));
      expect(find.byType(OffersScreen), findsOneWidget);
    });

    testWidgets('nothing, when it is only a picture', (tester) async {
      await tapBanner(tester, banner(1));
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(RestaurantListScreen), findsNothing);
    });
  });

  group("instead of banners, the app's own welcome", () {
    testWidgets('while Home loads: the shape of a banner', (tester) async {
      final answer = Completer<ResponseBody>();
      await tester.pumpApp(FakeServer((_) => answer.future));
      expect(find.byType(PromoCarouselSkeleton), findsOneWidget);

      answer.complete(FakeServer.json({'banners': [banner(1)]}));
      await tester.runFrames();
      expect(find.byType(PromoCarouselSkeleton), findsNothing);
      expect(find.text('Banner 1'), findsOneWidget);
    });

    testWidgets('no banners switched on: it opens all restaurants',
        (tester) async {
      await tester.pumpApp(serverWith([]));
      expect(find.byType(PromoCarousel), findsNothing);
      expect(find.byType(WelcomeBannerCard), findsOneWidget);
      expect(find.text(AppStrings.browseRestaurants), findsOneWidget);

      await tester.tap(find.byType(WelcomeBannerCard));
      await tester.runFrames();
      expect(query(tester), const RestaurantQuery());
    });

    testWidgets('Home could not be loaded: above the error', (tester) async {
      await tester.pumpApp(
        FakeServer(
          (_) => FakeServer.json({'detail': 'Server problem'}, status: 500),
        ),
      );
      expect(find.byType(WelcomeBannerCard), findsOneWidget);
      expect(find.byType(ErrorState), findsOneWidget);
    });
  });
}
