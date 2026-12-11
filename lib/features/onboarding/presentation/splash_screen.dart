import 'package:flutter/material.dart';

import '../../../core/core.dart';

/// Shown while the app checks for saved tokens. The router moves on by
/// itself (home, login or onboarding) as soon as the check is done.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: AppSpacing.borderRadiusXxl,
                ),
                child: const Icon(
                  Icons.delivery_dining_rounded,
                  size: AppSpacing.iconGiant,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                AppStrings.appName,
                style: AppTextStyles.displaySmall(color: AppColors.white),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.appTagline,
                style: AppTextStyles.bodyLarge(
                  color: AppColors.white.withAlpha(220),
                ),
              ),
              const SizedBox(height: AppSpacing.huge),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
