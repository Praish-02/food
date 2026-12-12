import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../application/cart_controller.dart';

/// "3 items • ₹540 ... View cart →". Opens the cart. Takes no space while the
/// cart is empty.
class ViewCartBar extends ConsumerWidget {
  const ViewCartBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);

    return AnimatedSize(
      duration: AppSpacing.durationFast,
      alignment: Alignment.topCenter,
      child: cart.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: AppSpacing.paddingAllSm,
              child: PressableCard(
                color: context.accentColor,
                onTap: () => context.go(AppRoutes.cart),
                child: Padding(
                  padding: AppSpacing.paddingAllLg,
                  child: _content(
                    context,
                    '${formatItemCount(cart.itemCount)}'
                    ' • ${formatPrice(cart.itemTotal)}',
                  ),
                ),
              ),
            ),
    );
  }

  Widget _content(BuildContext context, String summary) {
    final color = context.onAccentColor;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Icon(
          Icons.shopping_cart_outlined,
          size: AppSpacing.iconMd,
          color: color,
        ),
        // flex: 3/5 and 2/5 of the width, so that both texts still fit with
        // a large font.
        Expanded(
          flex: 3,
          child: Text(summary, style: AppTextStyles.button(color: color)),
        ),
        Expanded(
          flex: 2,
          child: Text(
            AppStrings.viewCart,
            textAlign: TextAlign.end,
            style: AppTextStyles.button(color: color),
          ),
        ),
        Icon(
          Icons.arrow_forward_rounded,
          size: AppSpacing.iconMd,
          color: color,
        ),
      ],
    );
  }
}
