import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import 'push_messages.dart';

/// Tells Django to which phone it has to send the notifications.
///
/// Nothing in here ever shows an error: without notifications the app still
/// works, and it tries again at the next start.
class PushRegistration {
  PushRegistration(this._messages, this._dio);

  final PushMessages _messages;
  final Dio _dio;

  /// What Django knows now. Null = no notifications on this phone.
  String? _token;
  StreamSubscription<String>? _newTokens;

  /// After the login, and every time the app starts.
  Future<void> add() async {
    _newTokens ??= _messages.newTokens.listen(_send);
    final token = await _messages.getToken();
    if (token != null) await _send(token);
  }

  /// Before the logout, so that the next user of this phone doesn't get them.
  Future<void> remove() async {
    unawaited(_newTokens?.cancel());
    _newTokens = null;
    final token = _token;
    if (token == null) return;
    _token = null;
    await _post(ApiEndpoints.removeDevice, {'token': token});
  }

  Future<void> _send(String token) {
    _token = token;
    return _post(ApiEndpoints.devices, {'token': token, 'app': 'customer'});
  }

  Future<void> _post(String path, Map<String, String> data) async {
    try {
      await _dio.post<dynamic>(path, data: data);
    } on DioException {
      // Ignored on purpose, see above.
    }
  }
}

final pushRegistrationProvider = Provider<PushRegistration>((ref) {
  return PushRegistration(
    ref.watch(pushMessagesProvider),
    ref.watch(dioProvider),
  );
});
