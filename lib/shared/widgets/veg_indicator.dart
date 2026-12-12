import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';

/// The square with a dot used on Indian food labels:
/// green = vegetarian, red = non-vegetarian.
class VegIndicator extends StatelessWidget {
  const VegIndicator({super.key, required this.isVeg});

  final bool isVeg;

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? AppColors.vegGreen : AppColors.nonVegRed;
    // The label is read aloud by screen readers: colour alone isn't enough.
    return Semantics(
      label: isVeg ? AppStrings.veg : AppStrings.nonVeg,
      child: Container(
        width: AppSpacing.iconSm,
        height: AppSpacing.iconSm,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.5),
          borderRadius: AppSpacing.borderRadiusXs,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
