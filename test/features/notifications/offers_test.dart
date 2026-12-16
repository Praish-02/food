import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/home/presentation/home_screen.dart';
import 'package:food/features/home/presentation/widgets/home_header.dart';
import 'package:food/features/notifications/data/offer.dart';
import 'package:food/features/notifications/presentation/offers_screen.dart';
import 'package:food/features/restaurant/presentation/restaurant_detail_screen.dart';

import '../../helpers/fake_push.dart';
import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  final now = DateTime.now();

  Json offerJson({
    int id = 1,
    String title = 'Diwali offer',
    String body = '20% off on sweets',
    required DateTime sentAt,
    int? restaurant,
  }) =>
      {
        'id': id,
        'title': title,
        'body': body,
        'image': null,
        'restaurant': restaurant,
        'sent_at': sentAt.toUtc().toIso8601String(),
      };

  /// The offers at Django, newest first. Null = Django has a problem.
  late List<Json>? offers;
  late FakeServer server;

  setUp(() {
    offers = [
      offerJson(
        id: 2,
        sentAt: now.subtract(const Duration(minutes: 5)),
        restaurant: 3,
      ),
      offerJson(
        title: 'Happy Holi',
        body: 'From all of us',
        sentAt: now.subtract(const Duration(days: 3)),
      ),
    ];
    server = FakeServer(
      (request) => switch (request.path) {
        ApiEndpoints.home => FakeServer.json(homeJson()),
        ApiEndpoints.offers => offers == null
            ? FakeServer.json({'detail': 'Server problem'}, status: 500)
            : FakeServer.json(offers),
        '/restaurants/3/' => FakeServer.json(restaurantDetailJson()),
        ApiEndpoints.userMe => FakeServer.json(userJson),
        ApiEndpoints.addresses => FakeServer.json(<Json>[]),
        ApiEndpoints.devices => FakeServer.json(null, status: 204),
        _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
      },
    );
  });

  final bell = find.byTooltip(AppStrings.offersAndNews);

  bool hasRedDot(WidgetTester tester) => tester
      .widget<Badge>(find.descendant(of: bell, matching: find.byType(Badge)))
      .isLabelVisible;

  Future<void> openBell(WidgetTester tester) async {
    await tester.tap(bell);
    await tester.runFrames();
  }

  test('an offer from the JSON of Django', () {
    final offer = Offer.fromJson({
      'id': 4,
      'title': 'New on FoodDash',
      'body': 'Try Wok Express',
      'image': 'https://res.cloudinary.com/demo/image/upload/offer.jpg',
      'restaurant': 3,
      'sent_at': '2026-12-17T06:00:00Z',
    });
    expect(offer.id, 4);
    expect(offer.title, 'New on FoodDash');
    expect(offer.body, 'Try Wok Express');
    expect(offer.image, endsWith('offer.jpg'));
    expect(offer.restaurantId, 3);
    expect(offer.sentAt, DateTime.utc(2026, 12, 17, 6).toLocal());
    expect(offer.sentAt.isUtc, isFalse); // shown in the phone's time

    final wish = Offer.fromJson({
      ...offerJson(sentAt: now),
      'image': null,
      'restaurant': null,
    });
    expect(wish.image, isNull);
    expect(wish.restaurantId, isNull);
  });

  testWidgets('a new offer gives the bell a red dot, until the page is seen',
      (tester) async {
    final prefs = FakePrefs();
    await tester.pumpApp(server, prefs: prefs, offers: null);
    expect(hasRedDot(tester), isTrue);

    await openBell(tester);
    expect(find.byType(OffersScreen), findsOneWidget);
    expect(find.text('Diwali offer'), findsOneWidget);
    expect(find.text('20% off on sweets'), findsOneWidget);
    expect(find.text('5 min ago'), findsOneWidget);
    expect(find.text('Happy Holi'), findsOneWidget);
    // Both are new: nothing was seen before.
    expect(find.text(AppStrings.newOffer), findsNWidgets(2));

    await tester.pressBack();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(hasRedDot(tester), isFalse);
    // Kept on the phone: no dot after a restart either.
    final newest = DateTime.parse(offers!.first['sent_at'] as String);
    expect(prefs.offersSeenAt, newest.toLocal());
  });

  testWidgets('only offers after the last visit are new', (tester) async {
    final seen = now.subtract(const Duration(days: 1));
    await tester.pumpApp(
      server,
      prefs: FakePrefs(offersSeenAt: seen),
      offers: null,
    );
    expect(hasRedDot(tester), isTrue);

    await openBell(tester);
    expect(find.text(AppStrings.newOffer), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(Card, 'Diwali offer'),
        matching: find.text(AppStrings.newOffer),
      ),
      findsOneWidget,
    );
  });

  testWidgets('no dot when everything was seen; pulling down finds a new one',
      (tester) async {
    final newest = DateTime.parse(offers!.first['sent_at'] as String);
    await tester.pumpApp(
      server,
      prefs: FakePrefs(offersSeenAt: newest.toLocal()),
      offers: null,
    );
    expect(hasRedDot(tester), isFalse);

    offers = [offerJson(id: 3, sentAt: now), ...offers!];
    await tester.fling(find.byType(HomeHeader), const Offset(0, 400), 1000);
    await tester.runFrames();
    expect(hasRedDot(tester), isTrue);
  });

  testWidgets('a notification while the app is open brings the dot',
      (tester) async {
    offers = [];
    final push = FakePushMessages();
    await tester.pumpApp(server, loggedIn: true, push: push, offers: null);
    expect(hasRedDot(tester), isFalse);

    offers = [offerJson(sentAt: now)];
    push.receiveOffer();
    await tester.runFrames();
    expect(hasRedDot(tester), isTrue);
  });

  testWidgets('no offers: no dot, and the page says so', (tester) async {
    offers = [];
    await tester.pumpApp(server, offers: null);
    expect(hasRedDot(tester), isFalse);

    await openBell(tester);
    expect(find.text(AppStrings.noOffers), findsOneWidget);
  });

  testWidgets('an offer with a restaurant opens it, a wish opens nothing',
      (tester) async {
    await tester.pumpApp(server, offers: null);
    await openBell(tester);

    await tester.tap(find.text('Happy Holi'));
    await tester.runFrames();
    expect(find.byType(OffersScreen), findsOneWidget);

    await tester.tap(find.text('Diwali offer'));
    await tester.runFrames();
    final restaurant = tester.widget<RestaurantDetailScreen>(
      find.byType(RestaurantDetailScreen),
    );
    expect(restaurant.restaurantId, 3);
    await tester.pressBack();
    expect(find.byType(OffersScreen), findsOneWidget);
  });

  testWidgets('Django has a problem: no dot, and the page can retry',
      (tester) async {
    final saved = offers;
    offers = null;
    await tester.pumpApp(server, offers: null);
    expect(hasRedDot(tester), isFalse);

    await openBell(tester);
    expect(find.text('Server problem'), findsOneWidget);

    offers = saved;
    await tester.tap(find.text(AppStrings.retry));
    await tester.runFrames();
    expect(find.text('Diwali offer'), findsOneWidget);
  });
}
