import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_prefs.dart';
import '../../catalog/data/menu_item.dart';
import '../../catalog/data/restaurant.dart';
import '../data/cart.dart';

/// The cart. It lives on the phone, so guests have one too, and it is still
/// there when the app starts again.
class CartController extends Notifier<Cart> {
  @override
  Cart build() {
    final saved = ref.watch(appPrefsProvider).cartJson;
    if (saved == null) return const Cart();
    try {
      return Cart.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      // Saved by another version of the app. Start with an empty cart
      // instead of crashing every time.
      return const Cart();
    }
  }

  /// False when the cart has dishes from another restaurant. Ask the user
  /// first, then call [clear].
  bool canAddFrom(int restaurantId) =>
      state.isEmpty || state.restaurantId == restaurantId;

  /// Adds one of [dish].
  void add(
    MenuItem dish, {
    required int restaurantId,
    required String restaurantName,
  }) {
    assert(canAddFrom(restaurantId), 'One restaurant per cart');
    final cart = state.isEmpty
        ? Cart(restaurantId: restaurantId, restaurantName: restaurantName)
        : state;
    _save(cart.withQuantity(dish, cart.quantityOf(dish.id) + 1));
  }

  /// Takes one of [dish] out.
  void removeOne(MenuItem dish) =>
      _save(state.withQuantity(dish, state.quantityOf(dish.id) - 1));

  /// Takes all of [dish] out.
  void removeAll(MenuItem dish) => _save(state.withQuantity(dish, 0));

  void clear() => _save(const Cart());

  /// Puts the current names and prices in the cart.
  void updateFrom(RestaurantDetail restaurant) {
    // The cart can have changed while Django was answering.
    if (state.restaurantId == restaurant.summary.id) {
      _save(state.updatedFrom(restaurant));
    }
  }

  void _save(Cart cart) {
    state = cart;
    ref.read(appPrefsProvider).setCartJson(jsonEncode(cart.toJson()));
  }
}

final cartProvider =
    NotifierProvider<CartController, Cart>(CartController.new);
