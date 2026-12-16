import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import 'app_cached_image.dart';
import 'app_tag.dart';
import 'quantity_button.dart';
import 'veg_indicator.dart';

/// One dish in a list of a menu, as wide as it is allowed to be: the veg
/// mark, name, description and price on the left, the picture on the right
/// with ADD on top of it. Has no background of its own: it goes on a card or band.
///
/// The picture is as high as the text next to it.
class MenuItemRow extends StatelessWidget {
  const MenuItemRow({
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

  /// Null when there is no picture: an icon takes its place.
  final String? imageUrl;
  final bool isBestseller;

  /// False = sold out: the dish is grey and can't be added.
  final bool isAvailable;

  /// How many are in the cart.
  final int quantity;

  /// Null when adding isn't possible, e.g. because the restaurant is closed.
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  /// Takes the colour out of the picture of a sold-out dish.
  static const _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    // IntrinsicHeight: as high as the text needs, so that the picture can be
    // as high as the text next to it.
    return IntrinsicHeight(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.menuRowMinHeight,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _details(context)),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                0,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: SizedBox(
                width: AppSpacing.menuRowPictureWidth,
                child: _picture(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _details(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VegIndicator(isVeg: isVeg),
          const SizedBox(height: AppSpacing.sm),
          _greyWhenSoldOut(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleLarge(
                    color: context.textPrimaryColor,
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
          // Spacer: the price is at the bottom, also when the picture makes
          // the row higher than the text.
          const Spacer(),
          const SizedBox(height: AppSpacing.sm),
          // Wrap: the labels go below the price when there is no room.
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                formatPrice(price),
                style: AppTextStyles.price(
                  color: isAvailable
                      ? context.priceColor
                      : context.textSecondaryColor,
                ),
              ),
              if (!isAvailable)
                const AppTag(
                  label: AppStrings.soldOut,
                  color: AppColors.darkGrey,
                ),
              if (isBestseller) const AppTag.bestseller(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _picture(BuildContext context) {
    final picture = AppCachedImage(
      imageUrl: imageUrl,
      width: AppSpacing.menuRowPictureWidth,
    );

    // Only positioned children: the picture takes the height of the text
    // next to it, and doesn't decide it.
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: AppSpacing.borderRadiusMd,
            child: isAvailable
                ? picture
                : ColorFiltered(colorFilter: _greyscale, child: picture),
          ),
        ),
        Positioned(
          left: AppSpacing.sm,
          right: AppSpacing.sm,
          bottom: AppSpacing.sm,
          child: Align(
            alignment: Alignment.centerRight,
            // FittedBox: smaller instead of cut off, e.g. with a large font.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _OnPicture(
                // Behind an ADD that can't be pressed, which has no colour.
                color: context.cardColor,
                radius: AppSpacing.radiusSm,
                child: QuantityButton(
                  quantity: quantity,
                  compact: true,
                  onIncrement: isAvailable ? onAdd : null,
                  onDecrement: onRemove,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _greyWhenSoldOut(Widget child) =>
      isAvailable ? child : Opacity(opacity: 0.5, child: child);
}

/// Lifts something off the picture with a small shadow, so that it can be
/// seen on any photo.
class _OnPicture extends StatelessWidget {
  const _OnPicture({
    required this.child,
    this.color,
    this.radius = AppSpacing.radiusXs,
  });

  final Widget child;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: AppShadows.onPicture,
      ),
      child: child,
    );
  }
}
