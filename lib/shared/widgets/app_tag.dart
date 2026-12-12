import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';

/// Small filled label, e.g. "Closed" on top of a restaurant's picture.
class AppTag extends StatelessWidget {
  const AppTag({
    super.key,
    required this.label,
    required this.color,
    this.textColor = AppColors.white,
  });

  const AppTag.bestseller({super.key})
      : label = AppStrings.bestseller,
        color = AppColors.highlight,
        textColor = AppColors.onHighlight;

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppSpacing.borderRadiusXs,
      ),
      child: Text(label, style: AppTextStyles.labelSmall(color: textColor)),
    );
  }
}
