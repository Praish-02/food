import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_cached_image.dart';
import 'quantity_button.dart';

/// A single menu item row — shows name, price, description, image, and quantity controls.
class MenuItemTile extends StatelessWidget {
  const MenuItemTile({
    super.key,
    required this.name,
    required this.price,
    this.description,
    this.imageUrl,
    this.isVeg = true,
    this.quantity = 0,
    this.onIncrement,
    this.onDecrement,
    this.isBestseller = false,
  });

  final String name;
  final double price;
  final String? description;
  final String? imageUrl;
  final bool isVeg;
  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final bool isBestseller;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: item info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Veg / non-veg indicator
                _VegIndicator(isVeg: isVeg),
                const SizedBox(height: AppSpacing.xs),

                // Name
                Text(
                  name,
                  style: AppTextStyles.titleMedium(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                if (isBestseller) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.rating.withAlpha(30),
                      borderRadius: AppSpacing.borderRadiusXs,
                      border: Border.all(
                        color: AppColors.rating.withAlpha(80),
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      '★ Bestseller',
                      style: AppTextStyles.labelSmall(
                        color: AppColors.rating,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.xs),

                // Price
                Text(
                  '₹${price.toStringAsFixed(0)}',
                  style: AppTextStyles.priceSmall(),
                ),

                if (description != null && description!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    description!,
                    style: AppTextStyles.bodySmall(
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          // Right: image + quantity button
          Column(
            children: [
              if (imageUrl != null && imageUrl!.isNotEmpty) ...[
                AppCachedImage(
                  imageUrl: imageUrl!,
                  width: AppSpacing.thumbnailLg,
                  height: AppSpacing.thumbnailLg,
                  borderRadius: AppSpacing.radiusMd,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],

              // Quantity control
              if (onIncrement != null && onDecrement != null)
                QuantityButton(
                  quantity: quantity,
                  onIncrement: onIncrement!,
                  onDecrement: onDecrement!,
                  compact: true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small veg/non-veg square indicator.
class _VegIndicator extends StatelessWidget {
  const _VegIndicator({required this.isVeg});
  final bool isVeg;

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? AppColors.vegGreen : AppColors.nonVegRed;

    return Container(
      width: 16,
      height: 16,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
