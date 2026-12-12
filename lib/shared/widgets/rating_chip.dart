import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';

/// Small coloured label with a star, e.g. "★ 4.5".
/// Shows "New" for a restaurant that has no rating yet (0).
class RatingChip extends StatelessWidget {
  const RatingChip({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final hasRating = rating > 0;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: hasRating ? _color : AppColors.info,
        borderRadius: AppSpacing.borderRadiusXs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasRating) ...[
            const Icon(Icons.star_rounded, size: 12, color: AppColors.white),
            const SizedBox(width: 2),
          ],
          Text(
            hasRating ? rating.toStringAsFixed(1) : AppStrings.newRestaurant,
            style: AppTextStyles.labelSmall(color: AppColors.white),
          ),
        ],
      ),
    );
  }

  Color get _color {
    if (rating >= 4.0) return AppColors.success;
    if (rating >= 3.0) return AppColors.warning;
    return AppColors.error;
  }
}
