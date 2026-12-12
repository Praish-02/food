import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../catalog/data/menu_item.dart';
import '../application/cart_controller.dart';

/// For every ADD and + button. Asks first when the cart has dishes from
/// another restaurant, because those have to go.
Future<void> addToCart(
  BuildContext context,
  WidgetRef ref,
  MenuItem dish, {
  required int restaurantId,
  required String restaurantName,
}) async {
  final cart = ref.read(cartProvider.notifier);

  if (!cart.canAddFrom(restaurantId)) {
    final replace = await showAppDialog(
      context: context,
      title: AppStrings.replaceCartTitle,
      message: AppStrings.replaceCartMessage,
      confirmText: AppStrings.replaceCart,
      cancelText: AppStrings.keepCart,
      icon: Icons.swap_horiz_rounded,
    );
    if (replace != true) return;
    cart.clear();
  }

  cart.add(dish, restaurantId: restaurantId, restaurantName: restaurantName);
}
