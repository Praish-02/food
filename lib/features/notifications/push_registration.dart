import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/storage/app_prefs.dart';
import 'push_messages.dart';

/// Where Django sends offers and festival wishes, to all customers at once.
/// The same name as Announcement.CUSTOMER_TOPIC in Django.
const offersTopic = 'customer-offers';

/// Tells Django to which phone it has to send the notifications, and joins
/// the offers when the user wants them.
///
/// Nothing in here ever shows an error: without notifications the app still
/// works, and it tries again at the next start.
class PushRegistration {
  PushRegistration(this._messages, this._dio, this._prefs);

  final PushMessages _messages;
  final Dio _dio;
  final AppPrefs _prefs;

  /// What Django knows now. Null = no notifications on this phone.
  String? _token;
  StreamSubscription<String>? _newTokens;

  /// After the login, and every time the app starts.
  Future<void> add() async {
    _newTokens ??= _messages.newTokens.listen(_send);
    final token = await _messages.getToken();
    if (token == null) return;
    await _send(token);
    if (_prefs.offersEnabled) await _messages.subscribe(offersTopic);
  }

  /// Before the logout, so that the next user of this phone doesn't get them.
  Future<void> remove() async {
    final token = _token;
    forget();
    if (token == null) return;
    await _post(ApiEndpoints.removeDevice, {'token': token});
  }

  /// Stops listening and leaves the offers, without telling Django. For a
  /// deleted account, which Django already forgot with its phones.
  void forget() {
    unawaited(_newTokens?.cancel());
    _newTokens = null;
    if (_token == null) return;
    _token = null;
    // Not waited for: the logout shouldn't wait for Firebase.
    unawaited(_messages.unsubscribe(offersTopic));
  }

  /// The switch on the profile page. Remembered for the next login.
  Future<void> setOffers(bool on) async {
    await _prefs.setOffersEnabled(on);
    if (_token == null) return; // joins at the next login
    await (on
        ? _messages.subscribe(offersTopic)
        : _messages.unsubscribe(offersTopic));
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
    ref.watch(appPrefsProvider),
  );
});

/// Whether the user wants offers and festival wishes. Order updates always
/// come.
class OffersController extends Notifier<bool> {
  @override
  bool build() => ref.watch(appPrefsProvider).offersEnabled;

  void choose(bool on) {
    state = on;
    unawaited(ref.read(pushRegistrationProvider).setOffers(on));
  }
}

final offersEnabledProvider = NotifierProvider<OffersController, bool>(
  OffersController.new,
);
