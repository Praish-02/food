import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';

import '../helpers/fake_server.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('logs the address and status, but never a token', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'SECRET-saved-access',
      'refresh_token': 'SECRET-saved-refresh',
    });
    final log = <String>[];
    final originalPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add(message ?? '');
    addTearDown(() => debugPrint = originalPrint);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final server = FakeServer(
      (request) => request.path == ApiEndpoints.home
          ? FakeServer.json({'detail': 'Server problem'}, status: 500)
          : FakeServer.json({
              'access': 'SECRET-new-access',
              'refresh': 'SECRET-new-refresh',
            }),
    );
    // The app's real Dio, with its real interceptors.
    final dio = container.read(dioProvider)..httpClientAdapter = server;

    await dio.post<dynamic>(ApiEndpoints.verifyOtp, data: {'otp': 'SECRET'});
    await expectLater(
      dio.get<dynamic>(ApiEndpoints.home),
      throwsA(isA<DioException>()),
    );

    expect(server.requests.last.headers['Authorization'], contains('SECRET'));
    expect(log, [
      'POST ${AppConfig.baseUrl}/auth/verify-otp/ -> 200',
      'GET ${AppConfig.baseUrl}/home/ -> 500',
    ]);
  });
}
