import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';

/// Shown while the app checks for saved tokens. The router moves on by
/// itself (home, login or onboarding) as soon as the check is done.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.headerOverlayStyle, // a clock that can be read on it
      child: Scaffold(
        backgroundColor: context.headerColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppLogo(),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                AppStrings.appName,
                style: AppTextStyles.displaySmall(color: context.onHeaderColor),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.appTagline,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge(
                  color: context.onHeaderMutedColor,
                ),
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
