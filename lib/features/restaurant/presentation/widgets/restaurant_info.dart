import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/restaurant.dart';

/// Everything about the restaurant, between the picture and the menu.
class RestaurantInfo extends StatelessWidget {
  const RestaurantInfo({super.key, required this.restaurant});

  final RestaurantSummary restaurant;

  @override
  Widget build(BuildContext context) {
    final secondary = context.textSecondaryColor;

    return Padding(
      padding: AppSpacing.paddingAllLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Text(
            restaurant.name,
            style: AppTextStyles.headlineMedium(
              color: context.textPrimaryColor,
            ),
          ),
          if (restaurant.categories.isNotEmpty)
            Text(
              restaurant.categoryNames,
              style: AppTextStyles.bodyMedium(color: secondary),
            ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RatingLabel(rating: restaurant.rating),
              if (restaurant.ratingCount > 0)
                Text(
                  formatRatingCount(restaurant.ratingCount),
                  style: AppTextStyles.labelMedium(color: secondary),
                ),
              if (restaurant.isOpen)
                const AppTag(
                  label: AppStrings.openNow,
                  color: AppColors.success,
                )
              else
                const AppTag(
                  label: AppStrings.closed,
                  color: AppColors.darkGrey,
                ),
              if (restaurant.isPureVeg)
                const AppTag(
                  label: AppStrings.pureVeg,
                  color: AppColors.vegGreen,
                ),
            ],
          ),
          _InfoRow(
            icon: Icons.schedule_rounded,
            text: formatDeliveryTime(
              restaurant.deliveryTimeMin,
              restaurant.deliveryTimeMax,
            ),
          ),
          _InfoRow(
            icon: Icons.delivery_dining_rounded,
            text: formatDeliveryFee(restaurant.deliveryFee),
          ),
          if (restaurant.minOrderAmount > 0)
            _InfoRow(
              icon: Icons.shopping_bag_outlined,
              text: '${AppStrings.minimumOrder} '
                  '${formatPrice(restaurant.minOrderAmount)}',
            ),
          if (restaurant.area.isNotEmpty)
            _InfoRow(
              icon: Icons.location_on_outlined,
              text: restaurant.area,
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = context.textSecondaryColor;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Icon(icon, size: AppSpacing.iconMd, color: color),
        Expanded(
          child: Text(text, style: AppTextStyles.bodyMedium(color: color)),
        ),
      ],
    );
  }
}
