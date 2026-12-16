import 'dart:async';

import 'package:food/features/notifications/push_messages.dart';

/// Notifications without Firebase. A test decides what comes in.
class FakePushMessages implements PushMessages {
  FakePushMessages({this.isSetUp = true, this.token = 'phone-1', this.first});

  /// False = the app was built without google-services.json.
  final bool isSetUp;

  /// Null = Firebase can't be reached.
  String? token;

  /// The notification that started the app.
  PushMessage? first;

  /// The topics this phone joined.
  final topics = <String>{};

  final _newTokens = StreamController<String>.broadcast(sync: true);
  final _received = StreamController<PushMessage>.broadcast(sync: true);
  final _tapped = StreamController<PushMessage>.broadcast(sync: true);

  void changeToken(String token) => _newTokens.add(token);
  void receive(int orderId) => _received.add(message(orderId));
  void tap(int orderId) => _tapped.add(message(orderId));
  void receiveOffer({int? restaurantId}) =>
      _received.add(offer(restaurantId: restaurantId));
  void tapOffer({int? restaurantId}) =>
      _tapped.add(offer(restaurantId: restaurantId));

  static PushMessage message(int orderId) => PushMessage(
        orderId: orderId,
        title: 'Title $orderId',
        body: 'Body $orderId',
      );

  static PushMessage offer({int? restaurantId}) => PushMessage(
        restaurantId: restaurantId,
        title: 'Happy Diwali',
        body: 'From all of us',
      );

  @override
  Future<bool> start() async => isSetUp;

  @override
  Future<String?> getToken() async => token;

  @override
  Stream<String> get newTokens => _newTokens.stream;

  @override
  Future<void> subscribe(String topic) async => topics.add(topic);

  @override
  Future<void> unsubscribe(String topic) async => topics.remove(topic);

  @override
  Stream<PushMessage> get received => _received.stream;

  @override
  Stream<PushMessage> get tapped => _tapped.stream;

  @override
  Future<PushMessage?> tappedToStart() async {
    final message = first;
    first = null; // Firebase gives it only once
    return message;
  }
}
