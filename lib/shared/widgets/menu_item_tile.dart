import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import 'app_cached_image.dart';
import 'app_tag.dart';
import 'quantity_button.dart';
import 'veg_indicator.dart';

/// One dish on a menu: the text on the left, the picture and the quantity
/// on the right.
class MenuItemTile extends StatelessWidget {
  const MenuItemTile({
    super.key,
    required this.name,
    required this.price,
    required this.isVeg,
    this.description = '',
    this.imageUrl,
    this.isBestseller = false,
    this.isAvailable = true,
    this.quantity = 0,
    this.onAdd,
    this.onRemove,
  });

  final String name;
  final double price;
  final bool isVeg;
  final String description;

  /// Null when there is no picture.
  final String? imageUrl;
  final bool isBestseller;

  /// False = sold out: the dish is grey and can't be added.
  final bool isAvailable;

  /// How many are in the cart.
  final int quantity;

  /// Null when adding isn't possible, e.g. because the restaurant is closed.
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Expanded(child: _details(context)),
          SizedBox(
            width: AppSpacing.thumbnailLg,
            child: Column(
              spacing: AppSpacing.sm,
              children: [
                if (imageUrl != null)
                  _greyWhenSoldOut(
                    AppCachedImage(
                      imageUrl: imageUrl,
                      width: AppSpacing.thumbnailLg,
                      height: AppSpacing.thumbnailLg,
                      borderRadius: AppSpacing.radiusMd,
                    ),
                  ),
                QuantityButton(
                  quantity: quantity,
                  onIncrement: isAvailable ? onAdd : null,
                  onDecrement: onRemove,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _details(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        // Wrap: goes to a second line when the labels are too wide.
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            VegIndicator(isVeg: isVeg),
            if (!isAvailable)
              const AppTag(
                label: AppStrings.soldOut,
                color: AppColors.darkGrey,
              ),
            if (isBestseller) const _BestsellerTag(),
          ],
        ),
        _greyWhenSoldOut(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMedium(
                  color: context.textPrimaryColor,
                ),
              ),
              Text(
                formatPrice(price),
                style: AppTextStyles.priceSmall(
                  color: isAvailable ? null : context.textSecondaryColor,
                ),
              ),
              if (description.isNotEmpty)
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall(
                    color: context.textSecondaryColor,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _greyWhenSoldOut(Widget child) =>
      isAvailable ? child : Opacity(opacity: 0.5, child: child);
}

class _BestsellerTag extends StatelessWidget {
  const _BestsellerTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.rating.withAlpha(30),
        borderRadius: AppSpacing.borderRadiusXs,
        border: Border.all(color: AppColors.rating),
      ),
      child: Text(
        '★ ${AppStrings.bestseller}',
        style: AppTextStyles.labelSmall(color: context.textPrimaryColor),
      ),
    );
  }
}
