import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/data/restaurant.dart';
import '../data/cart.dart';
import 'cart_controller.dart';

/// What Django says about the restaurant of the cart right now.
class CartCheck {
  const CartCheck({required this.restaurant, required this.pricesChanged});

  /// For the delivery fee, the minimum order and whether it is open.
  final RestaurantSummary restaurant;

  /// True when a dish became cheaper or more expensive since it was added.
  final bool pricesChanged;

  /// Why the user can't check out yet, or null when everything is fine.
  String? problemWith(Cart cart) {
    if (!restaurant.isOpen) return AppStrings.cartClosed;
    if (cart.items.any((item) => !item.dish.isAvailable)) {
      return AppStrings.cartSoldOut;
    }
    final missing = restaurant.minOrderAmount - cart.itemTotal;
    if (missing > 0) {
      return '${AppStrings.add} ${formatPrice(missing)} '
          '${AppStrings.toReachMinimum}';
    }
    return null;
  }
}

/// Looks the cart up in Django: updates the prices in the cart and gives the
/// delivery fee. Null when the cart is empty.
/// To check again: `ref.invalidate(cartCheckProvider)`.
final cartCheckProvider = FutureProvider.autoDispose<CartCheck?>((ref) async {
  // select: only runs again for another restaurant, not for every + or -.
  final id = ref.watch(cartProvider.select((cart) => cart.restaurantId));
  if (id == null) return null;

  final restaurant =
      await ref.watch(catalogRepositoryProvider).getRestaurant(id);

  final before = ref.read(cartProvider);
  ref.read(cartProvider.notifier).updateFrom(restaurant);
  final after = ref.read(cartProvider);

  return CartCheck(
    restaurant: restaurant.summary,
    pricesChanged: before.itemTotal != after.itemTotal,
  );
});
