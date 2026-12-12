import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../addresses/application/delivery_address.dart';
import '../../../addresses/presentation/change_delivery_address.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/cart_check.dart';
import '../../application/cart_controller.dart';
import 'cart_message.dart';

/// The checkout button, and above it the reason when it can't be used yet.
class CheckoutBar extends ConsumerWidget {
  const CheckoutBar({super.key});

  /// Goes to the first thing that is still missing.
  void _checkOut(BuildContext context, WidgetRef ref) {
    if (!ref.read(authControllerProvider).isLoggedIn) {
      // The cart is saved on the phone, so it is still there after the login.
      context.push(AppRoutes.loginThen(AppRoutes.cart));
    } else if (ref.read(deliveryAddressProvider).valueOrNull == null) {
      changeDeliveryAddress(context, ref);
    } else {
      // TODO(checkout): the payment, and placing the order.
      context.showSnackBar(AppStrings.checkoutNextStep);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final check = ref.watch(cartCheckProvider).valueOrNull;
    final problem = check?.problemWith(cart);
    // Guests don't have addresses, so for them this is always known.
    final isAddressKnown = ref.watch(deliveryAddressProvider).hasValue;

    return Material(
      color: context.cardColor,
      elevation: AppSpacing.elevationLg,
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            if (problem != null) CartMessage(problem),
            PrimaryButton(
              text: AppStrings.checkout,
              icon: Icons.lock_outline_rounded,
              // Also off while the delivery fee or the address isn't known.
              isEnabled: check != null && problem == null && isAddressKnown,
              onPressed: () => _checkOut(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
