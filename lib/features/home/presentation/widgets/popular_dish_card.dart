import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/menu_item.dart';

/// Card for one dish. Tapping it opens its restaurant.
class PopularDishCard extends StatelessWidget {
  const PopularDishCard({
    super.key,
    required this.dish,
    required this.onTap,
    required this.onAdd,
  });

  final PopularDish dish;
  final VoidCallback onTap;
  final VoidCallback onAdd;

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
            AppCachedImage(
              imageUrl: item.image,
              width: AppSpacing.dishCardWidth,
              height: AppSpacing.dishCardImageHeight,
            ),
            // Expanded + Spacer: the price and ADD are at the bottom of every
            // card, also next to a higher one.
            Expanded(
              child: Padding(
                padding: AppSpacing.paddingAllMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (item.isBestseller)
                          const Flexible(child: AppTag.bestseller()),
                        VegIndicator(isVeg: item.isVeg),
                      ],
                    ),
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
                      style: AppTextStyles.labelMedium(
                        color: context.accentTextColor,
                      ),
                    ),
                    if (item.description.isNotEmpty)
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall(
                          color: context.textSecondaryColor,
                        ),
                      ),
                    const Spacer(),
                    _PriceAndAdd(price: item.price, onAdd: onAdd),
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

class _PriceAndAdd extends StatelessWidget {
  const _PriceAndAdd({required this.price, required this.onAdd});

  final double price;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      // Wrap: ADD goes below the price when the user picked a large font.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            formatPrice(price),
            style: AppTextStyles.price(color: context.priceColor),
          ),
          QuantityButton(quantity: 0, compact: true, onIncrement: onAdd),
        ],
      ),
    );
  }
}
