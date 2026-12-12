import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/routes.dart';
import '../../core/core.dart';
import '../auth/application/auth_controller.dart';
import '../orders/application/order_providers.dart';
import 'push_messages.dart';
import 'push_registration.dart';

/// Around the whole app: switches the notifications on after the login, and
/// opens the order when the user taps one.
class PushListener extends ConsumerStatefulWidget {
  const PushListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends ConsumerState<PushListener> {
  StreamSubscription<OrderMessage>? _received;
  StreamSubscription<OrderMessage>? _tapped;

  @override
  void initState() {
    super.initState();
    ref.listenManual(authControllerProvider, (previous, next) {
      final wasLoggedIn = previous?.isLoggedIn ?? false;
      if (next.isLoggedIn && !wasLoggedIn) unawaited(_start());
    });
  }

  @override
  void dispose() {
    _received?.cancel();
    _tapped?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final messages = ref.read(pushMessagesProvider);
    if (!await messages.start() || !mounted) return;

    _received ??= messages.received.listen(_show);
    _tapped ??= messages.tapped.listen(_open);
    final first = await messages.tappedToStart();
    if (!mounted) return;
    if (first != null) _open(first);

    // Last, because this may ask the user for permission first.
    await ref.read(pushRegistrationProvider).add();
  }

  /// While the app is open, Android doesn't show the notification. So the app
  /// does it, and the order on the screen changes right away.
  void _show(OrderMessage message) {
    context.showSnackBar('${message.title}. ${message.body}');
    _refresh(message);
  }

  void _refresh(OrderMessage message) {
    ref.invalidate(ordersProvider);
    ref.invalidate(orderProvider(message.orderId));
  }

  void _open(OrderMessage message) {
    if (!ref.read(authControllerProvider).isLoggedIn) return;
    _refresh(message);
    // First the home screen, so that back goes there.
    ref.read(routerProvider)
      ..go(AppRoutes.home)
      ..push(AppRoutes.order(message.orderId));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
