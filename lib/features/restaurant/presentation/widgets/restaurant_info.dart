import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/restaurant.dart';

/// Everything about the restaurant in a card, between the picture and the
/// menu: who they are and their rating at the top, then how the delivery
/// works.
class RestaurantInfo extends StatelessWidget {
  const RestaurantInfo({super.key, required this.restaurant});

  final RestaurantSummary restaurant;

  @override
  Widget build(BuildContext context) {
    return ShadowCard(
      radius: AppSpacing.radiusXl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context),
          Divider(
            height: 1,
            indent: AppSpacing.lg,
            endIndent: AppSpacing.lg,
            color: context.borderColor,
          ),
          Padding(
            padding: AppSpacing.paddingAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                // Wrap: they go below each other when there is no room.
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _Fact(
                      icon: Icons.schedule_rounded,
                      text: formatDeliveryTime(
                        restaurant.deliveryTimeMin,
                        restaurant.deliveryTimeMax,
                      ),
                    ),
                    _Fact(
                      icon: Icons.delivery_dining_rounded,
                      text: formatDeliveryFee(restaurant.deliveryFee),
                    ),
                    if (restaurant.minOrderAmount > 0)
                      _Fact(
                        icon: Icons.shopping_bag_outlined,
                        text: '${AppStrings.minimumOrder} '
                            '${formatPrice(restaurant.minOrderAmount)}',
                      ),
                  ],
                ),
                if (restaurant.area.isNotEmpty) _area(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final secondary = context.textSecondaryColor;

    return DecoratedBox(
      // A warm glow at the top of the card that fades into it.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [context.tintColor, context.cardColor],
        ),
      ),
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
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
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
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
                ],
              ),
            ),
            _RatingBox(
              rating: restaurant.rating,
              count: restaurant.ratingCount,
            ),
          ],
        ),
      ),
    );
  }

  Widget _area(BuildContext context) {
    final color = context.textSecondaryColor;
    return Row(
      spacing: AppSpacing.xs,
      children: [
        Icon(Icons.location_on_outlined, size: AppSpacing.iconMd, color: color),
        Expanded(
          child: Text(
            restaurant.area,
            style: AppTextStyles.bodyMedium(color: color),
          ),
        ),
      ],
    );
  }
}

/// The rating and how many people gave one, in a small raised box.
class _RatingBox extends StatelessWidget {
  const _RatingBox({required this.rating, required this.count});

  final double rating;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: AppSpacing.ratingBoxMaxWidth,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(color: context.borderColor),
        boxShadow: context.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          RatingLabel(rating: rating),
          if (count > 0)
            Text(
              formatRatingCount(count),
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSmall(
                color: context.textSecondaryColor,
              ),
            ),
        ],
      ),
    );
  }
}

/// One thing about the delivery, e.g. how long it takes, in a tinted chip.
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.tintColor,
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Icon(icon, size: AppSpacing.iconSm, color: context.accentTextColor),
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.labelMedium(
                color: context.textPrimaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
