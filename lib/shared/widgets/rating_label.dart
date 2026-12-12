import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';

/// A golden star with the rating, e.g. "★ 4.5 (120)".
/// Shows "New" for a restaurant that has no rating yet (0).
class RatingLabel extends StatelessWidget {
  const RatingLabel({super.key, required this.rating, this.count});

  final double rating;

  /// How many people rated it. Left out when null or 0.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final hasRating = rating > 0;
    // Wrap: the count goes to a second line when the text is too wide.
    return Wrap(
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(
          hasRating ? Icons.star_rounded : Icons.auto_awesome_rounded,
          size: AppSpacing.iconSm,
          color: AppColors.highlight,
        ),
        Text(
          hasRating ? rating.toStringAsFixed(1) : AppStrings.newRestaurant,
          style: AppTextStyles.labelLarge(color: context.textPrimaryColor),
        ),
        if (hasRating && (count ?? 0) > 0)
          Text(
            '($count)',
            style: AppTextStyles.labelMedium(color: context.textSecondaryColor),
          ),
      ],
    );
  }
}
