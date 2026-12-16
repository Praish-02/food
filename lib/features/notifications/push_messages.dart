import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A notification: about an order, or an announcement for everybody (an
/// offer, a festival wish), which can be about a restaurant.
class PushMessage {
  const PushMessage({
    required this.title,
    required this.body,
    this.orderId,
    this.restaurantId,
  });

  final String title;
  final String body;

  /// Set when it is about an order: a tap opens that order.
  final int? orderId;

  /// Set when an announcement is about a restaurant: a tap opens it.
  final int? restaurantId;
}

/// The notifications that come in through Firebase. Everything of Firebase is
/// in this file, so that the tests can use a fake one.
///
/// While the app is closed or in the background, Android shows a notification
/// by itself. This class is only for what the app does with it.
class PushMessages {
  /// False when there are no notifications, because the app was built without
  /// google-services.json. Everything else works without it.
  Future<bool> start() async {
    try {
      await Firebase.initializeApp();
      return true;
    } catch (_) {
      debugPrint(
        'Notifications are off: there is no android/app/google-services.json. '
        'See NOTIFICATIONS.md in the docs of the backend.',
      );
      return false;
    }
  }

  /// Asks the user for permission (only the first time), and returns the
  /// address of this app on this phone. Null when Firebase can't be reached.
  Future<String?> getToken() async {
    try {
      await FirebaseMessaging.instance.requestPermission();
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      // No internet, or a phone without Google Play. Not the error itself in
      // the console: it could contain the token.
      debugPrint('Notifications are off: Firebase gave no token.');
      return null;
    }
  }

  /// Firebase sometimes changes the address.
  Stream<String> get newTokens => FirebaseMessaging.instance.onTokenRefresh;

  /// From now on this phone also gets what Django sends to everybody in
  /// [topic]. Firebase remembers it, also after the app was closed.
  Future<void> subscribe(String topic) =>
      _quietly(() => FirebaseMessaging.instance.subscribeToTopic(topic));

  Future<void> unsubscribe(String topic) =>
      _quietly(() => FirebaseMessaging.instance.unsubscribeFromTopic(topic));

  /// Came in while the app is open. Android doesn't show these.
  Stream<PushMessage> get received =>
      FirebaseMessaging.onMessage.map(_messageFrom);

  /// The user tapped a notification while the app was in the background.
  Stream<PushMessage> get tapped =>
      FirebaseMessaging.onMessageOpenedApp.map(_messageFrom);

  /// The notification that started the app, or null.
  Future<PushMessage?> tappedToStart() async {
    final message = await FirebaseMessaging.instance.getInitialMessage();
    return message == null ? null : _messageFrom(message);
  }

  static PushMessage _messageFrom(RemoteMessage message) => PushMessage(
        title: message.notification?.title ?? '',
        body: message.notification?.body ?? '',
        orderId: int.tryParse('${message.data['order_id']}'),
        restaurantId: int.tryParse('${message.data['restaurant_id']}'),
      );

  /// Offers are not important enough for an error: it tries again at the
  /// next start.
  static Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      debugPrint('Notifications: Firebase could not change the topics.');
    }
  }
}

final pushMessagesProvider = Provider<PushMessages>((ref) => PushMessages());
