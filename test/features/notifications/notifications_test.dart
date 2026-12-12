import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';

import '../../helpers/fake_push.dart';
import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeServer server;

  /// The status of order 12 at Django.
  late String status;

  setUp(() {
    status = 'placed';
    server = FakeServer(
      (request) => switch (request.path) {
        ApiEndpoints.home => FakeServer.json(homeJson()),
        ApiEndpoints.userMe => FakeServer.json(userJson),
        ApiEndpoints.addresses => FakeServer.json(<Json>[]),
        ApiEndpoints.orders => FakeServer.json({
            'count': 1,
            'next': null,
            'previous': null,
            'results': [orderJson(status: status)],
          }),
        '/orders/12/' => FakeServer.json(orderJson(status: status)),
        ApiEndpoints.devices ||
        ApiEndpoints.removeDevice =>
          FakeServer.json(null, status: 204),
        ApiEndpoints.logout => FakeServer.json(null),
        _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
      },
    );
  });

  List<Object?> sent(String path) => [
        for (final request in server.requests)
          if (request.path == path) request.data,
      ];

  testWidgets('Django hears about this phone, until the logout',
      (tester) async {
    final push = FakePushMessages();
    await tester.pumpApp(server, loggedIn: true, push: push);
    expect(sent(ApiEndpoints.devices), [
      {'token': 'phone-1', 'app': 'customer'},
    ]);

    await tester.tap(find.text(AppStrings.profile));
    await tester.runFrames();
    await tester.scrollAndTap(find.text(AppStrings.logout));
    await tester.tap(find.text(AppStrings.logout).last);
    await tester.runFrames();

    expect(sent(ApiEndpoints.removeDevice), [
      {'token': 'phone-1'},
    ]);
    final paths = [for (final request in server.requests) request.path];
    expect(
      paths.indexOf(ApiEndpoints.removeDevice),
      lessThan(paths.indexOf(ApiEndpoints.logout)),
    );
  });

  testWidgets('guests get no notifications', (tester) async {
    await tester.pumpApp(server, push: FakePushMessages());
    expect(sent(ApiEndpoints.devices), isEmpty);
  });

  testWidgets('everything works without Firebase', (tester) async {
    await tester.pumpApp(
      server,
      loggedIn: true,
      push: FakePushMessages(isSetUp: false),
    );
    expect(sent(ApiEndpoints.devices), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a notification opens the order', (tester) async {
    final push = FakePushMessages();
    await tester.pumpApp(server, loggedIn: true, push: push);

    status = 'accepted';
    push.tap(12);
    await tester.runFrames();

    expect(find.text('Order #12'), findsOneWidget);
    expect(find.text(AppStrings.statusAcceptedInfo), findsOneWidget);

    // Once more, while the order is open: not two on top of each other.
    push.tap(12);
    await tester.runFrames();
    await tester.pressBack();
    expect(find.text(AppStrings.popularDishes), findsOneWidget);
  });

  testWidgets('a notification can start the app', (tester) async {
    await tester.pumpApp(
      server,
      loggedIn: true,
      push: FakePushMessages(first: FakePushMessages.message(12)),
    );
    expect(find.text('Order #12'), findsOneWidget);
  });

  testWidgets('while the app is open, it shows the message and the new status',
      (tester) async {
    final push = FakePushMessages();
    await tester.pumpApp(server, loggedIn: true, push: push);
    push.tap(12);
    await tester.runFrames();
    expect(find.text(AppStrings.statusPlacedInfo), findsOneWidget);

    status = 'on_the_way';
    push.receive(12);
    await tester.runFrames(); // 1 second, so not the 30 seconds

    expect(find.text('Title 12. Body 12'), findsOneWidget);
    expect(find.text(AppStrings.statusOnTheWayInfo), findsOneWidget);
  });

  testWidgets('My Orders shows the new status right away', (tester) async {
    final push = FakePushMessages();
    await tester.pumpApp(server, loggedIn: true, push: push);
    await tester.tap(find.text(AppStrings.profile));
    await tester.runFrames();
    await tester.scrollAndTap(find.text(AppStrings.myOrders));
    expect(find.text(AppStrings.statusPlaced), findsOneWidget);

    status = 'accepted';
    push.receive(12);
    await tester.runFrames();
    expect(find.text(AppStrings.statusAccepted), findsOneWidget);
  });
}
