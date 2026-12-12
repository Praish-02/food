import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_cached_image.dart';
import 'rating_chip.dart';
import 'veg_indicator.dart';

/// Restaurant card used on the Home screen list.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.cuisines,
    required this.rating,
    required this.deliveryTime,
    this.distance,
    this.priceForTwo,
    this.isVeg = false,
    this.hasOffer = false,
    this.offerText,
    this.onTap,
  });

  final String name;
  final String? imageUrl;
  final String cuisines;
  final double rating;
  final String deliveryTime;
  final String? distance;
  final String? priceForTwo;
  final bool isVeg;
  final bool hasOffer;
  final String? offerText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: AppSpacing.borderRadiusLg,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Stack(
              children: [
                AppCachedImage(
                  imageUrl: imageUrl,
                  width: double.infinity,
                  height: AppSpacing.cardImageHeight,
                  borderRadius: AppSpacing.radiusLg,
                ),

                // Offer tag
                if (hasOffer && offerText != null)
                  Positioned(
                    left: AppSpacing.md,
                    bottom: AppSpacing.md,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: AppSpacing.borderRadiusSm,
                      ),
                      child: Text(
                        offerText!,
                        style: AppTextStyles.labelSmall(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + veg badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: AppTextStyles.titleLarge(
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isVeg) ...[
                        const SizedBox(width: AppSpacing.sm),
                        const VegIndicator(isVeg: true),
                      ],
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xs),

                  // Cuisines
                  Text(
                    cuisines,
                    style: AppTextStyles.bodySmall(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  // Rating · delivery time · price for two
                  Row(
                    children: [
                      RatingChip(rating: rating),

                      _dot(isDark),

                      // Delivery time
                      Icon(
                        Icons.access_time_rounded,
                        size: 13,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        deliveryTime,
                        style: AppTextStyles.labelMedium(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),

                      if (priceForTwo != null) ...[
                        _dot(isDark),
                        Text(
                          priceForTwo!,
                          style: AppTextStyles.labelMedium(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Text(
        '•',
        style: TextStyle(
          color: isDark
              ? AppColors.textTertiaryDark
              : AppColors.textTertiaryLight,
        ),
      ),
    );
  }
}
