import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/menu_item.dart';

/// Card for one dish: a big picture, the name and the restaurant, the price
/// and a round +. Tapping the card opens its restaurant.
class PopularDishCard extends StatelessWidget {
  const PopularDishCard({
    super.key,
    required this.dish,
    required this.onTap,
    required this.onAdd,
    required this.onRemove,
    this.quantity = 0,
  });

  final PopularDish dish;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  /// How many are in the cart.
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final item = dish.item;

    return SizedBox(
      width: AppSpacing.dishCardWidth,
      child: PressableCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AppCachedImage(
                  imageUrl: item.image,
                  width: AppSpacing.dishCardWidth,
                  height: AppSpacing.dishCardImageHeight,
                ),
                if (item.isBestseller)
                  const Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: AppTag.bestseller(),
                  ),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  // A white box, so that the mark shows on every picture.
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.xs / 2),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: AppSpacing.borderRadiusXs,
                    ),
                    child: VegIndicator(isVeg: item.isVeg),
                  ),
                ),
              ],
            ),
            // Expanded + Spacer: the price and + are at the bottom of every
            // card, also next to a higher one.
            Expanded(
              child: Padding(
                padding: AppSpacing.paddingAllMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium(
                        color: context.textPrimaryColor,
                      ),
                    ),
                    Text(
                      dish.restaurantName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(
                        color: context.textSecondaryColor,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      // Wrap: the button goes below the price when the user
                      // picked a large font.
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            formatPrice(item.price),
                            style: AppTextStyles.price(
                              color: context.priceColor,
                            ),
                          ),
                          if (quantity > 0)
                            QuantityButton(
                              quantity: quantity,
                              compact: true,
                              onIncrement: onAdd,
                              onDecrement: onRemove,
                            )
                          else
                            _AddButton(onPressed: onAdd),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The round + that puts the first one in the cart.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      onPressed: onPressed,
      tooltip: AppStrings.addToCart,
      icon: const Icon(Icons.add_rounded, size: AppSpacing.iconMd),
      style: IconButton.styleFrom(
        backgroundColor: context.accentColor,
        foregroundColor: context.onAccentColor,
        // Small to see, but the place to tap is as big as usual.
        fixedSize: const Size.square(AppSpacing.avatarSm),
        minimumSize: const Size.square(AppSpacing.avatarSm),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
