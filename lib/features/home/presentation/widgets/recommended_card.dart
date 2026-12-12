import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/restaurant.dart';

/// Narrow restaurant card for the sideways-scrolling "Recommended" row.
/// The wide one for lists is [RestaurantCard].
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

    return SizedBox(
      width: AppSpacing.compactCardWidth,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  AppCachedImage(
                    imageUrl: restaurant.coverImage,
                    width: AppSpacing.compactCardWidth,
                    height: AppSpacing.compactCardImageHeight,
                  ),
                  if (!restaurant.isOpen)
                    const Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: AppTag(
                        label: AppStrings.closed,
                        color: AppColors.darkGrey,
                      ),
                    ),
                ],
              ),
              Padding(
                padding: AppSpacing.paddingAllMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge(
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        RatingLabel(rating: restaurant.rating),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            formatDeliveryTime(
                              restaurant.deliveryTimeMin,
                              restaurant.deliveryTimeMax,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: details,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      formatDeliveryFee(restaurant.deliveryFee),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: details,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
