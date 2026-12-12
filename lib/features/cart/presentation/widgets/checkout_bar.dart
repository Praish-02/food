import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../application/cart_check.dart';
import '../../application/cart_controller.dart';
import 'cart_message.dart';

/// The checkout button, and above it the reason when it can't be used yet.
class CheckoutBar extends ConsumerWidget {
  const CheckoutBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final check = ref.watch(cartCheckProvider).valueOrNull;
    final problem = check?.problemWith(cart);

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
              // Also off while the delivery fee isn't known.
              isEnabled: check != null && problem == null,
              // TODO(checkout): log in if needed, then address and payment.
              onPressed: () =>
                  context.showSnackBar(AppStrings.checkoutNextStep),
            ),
          ],
        ),
      ),
    );
  }
}
