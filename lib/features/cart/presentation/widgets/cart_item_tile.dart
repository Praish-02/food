import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../data/cart.dart';

/// One dish in the cart: name and price on the left, quantity and total on
/// the right.
class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onAdd,
    required this.onRemove,
    required this.onRemoveAll,
  });

  final CartItem item;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onRemoveAll;

  @override
  Widget build(BuildContext context) {
    final dish = item.dish;

    return Padding(
      padding: AppSpacing.paddingAllLg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          VegIndicator(isVeg: dish.isVeg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  dish.name,
                  style: AppTextStyles.titleMedium(
                    color: context.textPrimaryColor,
                  ),
                ),
                Text(
                  formatPrice(dish.price),
                  style: AppTextStyles.bodyMedium(
                    color: context.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: AppSpacing.sm,
            children: [
              if (dish.isAvailable) ...[
                QuantityButton(
                  quantity: item.quantity,
                  onIncrement: onAdd,
                  onDecrement: onRemove,
                ),
                Text(
                  formatPrice(item.total),
                  style: AppTextStyles.price(color: context.priceColor),
                ),
              ] else ...[
                const AppTag(
                  label: AppStrings.soldOut,
                  color: AppColors.darkGrey,
                ),
                TextButton(
                  onPressed: onRemoveAll,
                  child: const Text(AppStrings.remove),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
