import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A notification about an order.
class OrderMessage {
  const OrderMessage({
    required this.orderId,
    required this.title,
    required this.body,
  });

  final int orderId;
  final String title;
  final String body;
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

  /// Came in while the app is open. Android doesn't show these.
  Stream<OrderMessage> get received => _orders(FirebaseMessaging.onMessage);

  /// The user tapped a notification while the app was in the background.
  Stream<OrderMessage> get tapped =>
      _orders(FirebaseMessaging.onMessageOpenedApp);

  /// The notification that started the app, or null.
  Future<OrderMessage?> tappedToStart() async {
    final message = await FirebaseMessaging.instance.getInitialMessage();
    return message == null ? null : _orderFrom(message);
  }

  static Stream<OrderMessage> _orders(Stream<RemoteMessage> messages) =>
      messages
          .map(_orderFrom)
          .where((message) => message != null)
          .cast<OrderMessage>();

  /// Null when it isn't about an order.
  static OrderMessage? _orderFrom(RemoteMessage message) {
    final orderId = int.tryParse('${message.data['order_id']}');
    if (orderId == null) return null;
    return OrderMessage(
      orderId: orderId,
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
    );
  }
}

final pushMessagesProvider = Provider<PushMessages>((ref) => PushMessages());
