import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_cached_image.dart';
import 'app_tag.dart';
import 'greyscale.dart';
import 'photo_ribbon.dart';
import 'pressable_card.dart';
import 'rating_label.dart';

/// Wide restaurant card for vertical lists. The photo of a closed restaurant
/// is black and white.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.cuisines,
    required this.rating,
    required this.deliveryTime,
    this.deliveryFee,
    this.priceForTwo,
    this.isOpen = true,
    this.isVeg = false,
    this.tag,
    this.onTap,
  });

  final String name;

  /// Null when there is no picture.
  final String? imageUrl;

  /// E.g. "Noodles, Dimsum". Can be empty.
  final String cuisines;
  final double rating;
  final String deliveryTime;
  final String? deliveryFee;
  final String? priceForTwo;
  final bool isOpen;

  /// True for a restaurant that is completely vegetarian.
  final bool isVeg;

  /// The photo tag from the admin panel, e.g. "Free delivery", or null.
  final String? tag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final secondary = context.textSecondaryColor;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardMargin,
        vertical: AppSpacing.sm,
      ),
      child: PressableCard(
        onTap: onTap,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _picture(),
              Padding(
                padding: AppSpacing.paddingAllMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge(
                        color: context.textPrimaryColor,
                      ),
                    ),
                    if (cuisines.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        cuisines,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall(color: secondary),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    // Wrap: goes to a second line when the text is too wide.
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        RatingLabel(rating: rating),
                        for (final detail in [
                          deliveryTime,
                          ?deliveryFee,
                          ?priceForTwo,
                        ])
                          Text(
                            detail,
                            style: AppTextStyles.labelMedium(color: secondary),
                          ),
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

  /// The picture with the labels on top of it.
  Widget _picture() {
    return Stack(
      children: [
        Greyscale(
          enabled: !isOpen,
          child: AppCachedImage(
            imageUrl: imageUrl,
            width: double.infinity,
            height: AppSpacing.cardImageHeight,
          ),
        ),
        Positioned(
          left: AppSpacing.sm,
          top: AppSpacing.sm,
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              if (!isOpen)
                const AppTag(
                  label: AppStrings.closed,
                  color: AppColors.darkGrey,
                ),
              if (isVeg)
                const AppTag(
                  label: AppStrings.pureVeg,
                  color: AppColors.vegGreen,
                ),
            ],
          ),
        ),
        if (tag != null)
          Positioned(
            left: 0,
            right: AppSpacing.xxxl,
            bottom: AppSpacing.md,
            child: PhotoRibbon(text: tag!),
          ),
      ],
    );
  }
}
