import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/core.dart';

/// Shown while the app checks for saved tokens. The router moves on by
/// itself (home, login or onboarding) as soon as the check is done.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // white clock on the dark colour
      child: Scaffold(
        backgroundColor: context.headerColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: context.accentColor,
                  borderRadius: AppSpacing.borderRadiusXxl,
                ),
                child: Icon(
                  Icons.delivery_dining_rounded,
                  size: AppSpacing.iconGiant,
                  color: context.onAccentColor,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                AppStrings.appName,
                style: AppTextStyles.displaySmall(color: AppColors.onHeader),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.appTagline,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge(color: AppColors.onHeaderMuted),
              ),
              const SizedBox(height: AppSpacing.huge),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: context.accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
