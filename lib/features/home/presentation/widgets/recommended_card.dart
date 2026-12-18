import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/restaurant.dart';

/// Low, wide restaurant card: the picture on the left, the text next to it.
/// The one with the big picture is [RestaurantCard]. The picture of a closed
/// restaurant is black and white.
class RecommendedCard extends StatelessWidget {
  const RecommendedCard({
    super.key,
    required this.restaurant,
    required this.onTap,
  });

  final RestaurantSummary restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final details = AppTextStyles.labelMedium(color: context.textSecondaryColor);
    final tag = restaurant.tag;

    return PressableCard(
      onTap: onTap,
      child: Padding(
        padding: AppSpacing.paddingAllMd,
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Greyscale(
              enabled: !restaurant.isOpen,
              child: AppCachedImage(
                imageUrl: restaurant.coverImage,
                width: AppSpacing.thumbnailMd,
                height: AppSpacing.thumbnailMd,
                borderRadius: AppSpacing.radiusMd,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    restaurant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleLarge(
                      color: context.textPrimaryColor,
                    ),
                  ),
                  if (restaurant.categories.isNotEmpty)
                    Text(
                      restaurant.categoryNames,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(
                        color: context.textSecondaryColor,
                      ),
                    ),
                  // Wrap: goes to a second line when the text is too wide.
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      RatingLabel(
                        rating: restaurant.rating,
                        count: restaurant.ratingCount,
                      ),
                      if (!restaurant.isOpen)
                        const AppTag(
                          label: AppStrings.closed,
                          color: AppColors.darkGrey,
                        ),
                      if (tag != null) PhotoTagLabel(text: tag),
                    ],
                  ),
                  Wrap(
                    spacing: AppSpacing.md,
                    children: [
                      Text(
                        formatDeliveryTime(
                          restaurant.deliveryTimeMin,
                          restaurant.deliveryTimeMax,
                        ),
                        style: details,
                      ),
                      Text(
                        formatDeliveryFee(restaurant.deliveryFee),
                        style: details,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.accentTextColor),
          ],
        ),
      ),
    );
  }
}
