import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../addresses/application/address_controller.dart';
import '../../cart/application/cart_check.dart';
import '../../cart/application/cart_controller.dart';
import '../data/order.dart';
import '../data/order_repository.dart';

/// Places the order. The state is true while Django is busy with it.
class CheckoutController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Orders what is in the cart, and empties the cart when Django saved it.
  /// [expectedTotal] is what the user saw. Throws [ApiException].
  Future<Order> placeOrder({
    required int addressId,
    required double expectedTotal,
  }) async {
    final cart = ref.read(cartProvider.notifier);

    Future<Order> send() => ref.read(orderRepositoryProvider).placeOrder(
          requestId: cart.requestId(),
          cart: ref.read(cartProvider),
          addressId: addressId,
          expectedTotal: expectedTotal,
        );

    state = true;
    try {
      var order = await send();
      if (!order.isOpen) {
        // Django knew this request: an earlier try did arrive, only its answer
        // got lost. That order is finished by now, so this is a new one.
        cart.forgetRequestId();
        order = await send();
      }
      cart.clear();
      return order;
    } on ApiException catch (e) {
      if (e.statusCode == 409) {
        // Something changed in the meantime: get the current prices.
        ref.invalidate(cartCheckProvider);
        if (e.code == 'address_gone') ref.invalidate(addressesProvider);
      }
      rethrow;
    } finally {
      state = false;
    }
  }
}

final checkoutProvider =
    NotifierProvider<CheckoutController, bool>(CheckoutController.new);
