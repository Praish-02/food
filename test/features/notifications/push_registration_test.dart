import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/notifications/push_messages.dart';
import 'package:food/features/notifications/push_registration.dart';

import '../../helpers/fake_push.dart';
import '../../helpers/fake_server.dart';
import '../../helpers/pump_app.dart';

/// What Django hears about this phone, without the app around it.
void main() {
  late FakeServer server;
  late FakePushMessages push;
  late FakePrefs prefs;
  late PushRegistration registration;

  setUp(() {
    server = FakeServer((_) => FakeServer.json(null, status: 204));
    push = FakePushMessages();
    prefs = FakePrefs();
    final container = ProviderContainer(
      overrides: [
        dioProvider.overrideWithValue(server.dio),
        pushMessagesProvider.overrideWithValue(push),
        appPrefsProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);
    registration = container.read(pushRegistrationProvider);
  });

  /// The tokens that were sent to [path].
  List<Object?> sent(String path) => [
        for (final request in server.requests)
          if (request.path == path) (request.data as Map)['token'],
      ];

  test('tells it when Firebase changes the address', () async {
    await registration.add();
    push.changeToken('phone-2');
    await pumpEventQueue();
    expect(sent(ApiEndpoints.devices), ['phone-1', 'phone-2']);

    await registration.remove();
    expect(sent(ApiEndpoints.removeDevice), ['phone-2']);
  });

  test('is quiet after the logout, until the next login', () async {
    await registration.add();
    await registration.remove();
    push.changeToken('phone-2');
    await pumpEventQueue();
    expect(sent(ApiEndpoints.devices), ['phone-1']);

    push.token = 'phone-2';
    await registration.add();
    push.changeToken('phone-3');
    await pumpEventQueue();
    expect(sent(ApiEndpoints.devices), ['phone-1', 'phone-2', 'phone-3']);
  });

  test('does not take back a phone that was never sent', () async {
    await registration.add();
    await registration.remove();

    // This time Firebase can't be reached.
    push.token = null;
    await registration.add();
    await registration.remove();
    expect(sent(ApiEndpoints.removeDevice), ['phone-1']);
  });

  test('joins the offers after the login, and leaves them at the logout',
      () async {
    await registration.add();
    expect(push.topics, {offersTopic});
    await registration.remove();
    await pumpEventQueue();
    expect(push.topics, isEmpty);
  });

  test('joins no offers when the user switched them off', () async {
    prefs.offersEnabled = false;
    await registration.add();
    expect(push.topics, isEmpty);
  });

  test('the switch works right away, and is remembered', () async {
    await registration.add();
    await registration.setOffers(false);
    expect(push.topics, isEmpty);
    expect(prefs.offersEnabled, isFalse);
    await registration.setOffers(true);
    expect(push.topics, {offersTopic});
    expect(prefs.offersEnabled, isTrue);
  });

  test('without Firebase, the switch is only remembered', () async {
    push.token = null;
    await registration.add();
    await registration.setOffers(false);
    await registration.setOffers(true);
    expect(push.topics, isEmpty);
    expect(prefs.offersEnabled, isTrue);
  });

  test('a problem at Django does not stop the login or the logout', () async {
    server.onRequest =
        (_) => FakeServer.json({'detail': 'Not now.'}, status: 500);
    await registration.add();
    await registration.remove();
    expect(server.requests, hasLength(2));
  });
}
