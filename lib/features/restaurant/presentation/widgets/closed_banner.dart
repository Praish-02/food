import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Explains why nothing can be added. Stays at the bottom of the screen, so
/// the reason is always visible next to the grey ADD buttons.
class ClosedBanner extends StatelessWidget {
  const ClosedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.darkGrey,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: AppSpacing.paddingAllLg,
          child: Row(
            spacing: AppSpacing.md,
            children: [
              const Icon(Icons.nightlight_outlined, color: AppColors.white),
              Expanded(
                child: Text(
                  AppStrings.closedMessage,
                  style: AppTextStyles.bodyMedium(color: AppColors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
