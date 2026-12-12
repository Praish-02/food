import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/notifications/push_messages.dart';
import 'package:food/features/notifications/push_registration.dart';

import '../../helpers/fake_push.dart';
import '../../helpers/fake_server.dart';

/// What Django hears about this phone, without the app around it.
void main() {
  late FakeServer server;
  late FakePushMessages push;
  late PushRegistration registration;

  setUp(() {
    server = FakeServer((_) => FakeServer.json(null, status: 204));
    push = FakePushMessages();
    final container = ProviderContainer(
      overrides: [
        dioProvider.overrideWithValue(server.dio),
        pushMessagesProvider.overrideWithValue(push),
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

  test('a problem at Django does not stop the login or the logout', () async {
    server.onRequest =
        (_) => FakeServer.json({'detail': 'Not now.'}, status: 500);
    await registration.add();
    await registration.remove();
    expect(server.requests, hasLength(2));
  });
}
