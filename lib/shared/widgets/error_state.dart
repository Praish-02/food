import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_text_styles.dart';
import 'primary_button.dart';

/// Error state widget — shown on API errors, no internet, timeouts, etc.
/// Displays an icon, title, subtitle, and a retry button.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.title,
    this.subtitle,
    this.icon,
    this.imagePath,
    this.onRetry,
    this.retryText,
    this.compact = false,
  });

  final String? title;
  final String? subtitle;
  final IconData? icon;
  final String? imagePath;
  final VoidCallback? onRetry;
  final String? retryText;
  final bool compact;

  /// Factory: No internet error.
  factory ErrorState.noInternet({VoidCallback? onRetry}) {
    return ErrorState(
      title: AppStrings.noInternet,
      subtitle: AppStrings.noInternetSubtitle,
      icon: Icons.wifi_off_rounded,
      onRetry: onRetry,
    );
  }

  /// Factory: Request timeout error.
  factory ErrorState.timeout({VoidCallback? onRetry}) {
    return ErrorState(
      title: AppStrings.timeout,
      subtitle: AppStrings.timeoutSubtitle,
      icon: Icons.timer_off_rounded,
      onRetry: onRetry,
    );
  }

  /// Factory: Generic error.
  factory ErrorState.generic({String? message, VoidCallback? onRetry}) {
    return ErrorState(
      title: AppStrings.somethingWentWrong,
      subtitle: message,
      icon: Icons.error_outline_rounded,
      onRetry: onRetry,
    );
  }

  /// For anything a provider can fail with. An [ApiException] already has a
  /// friendly message; other errors are bugs, so their text isn't shown.
  factory ErrorState.from(Object? error, {VoidCallback? onRetry}) {
    final apiError = error is ApiException ? error : null;
    return ErrorState(
      title: AppStrings.somethingWentWrong,
      subtitle: apiError?.message,
      icon: apiError != null && apiError.isNetworkError
          ? Icons.wifi_off_rounded
          : Icons.error_outline_rounded,
      onRetry: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon or image
            if (imagePath != null) ...[
              Image.asset(
                imagePath!,
                width: 120,
                height: 120,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _defaultIcon(),
              ),
            ] else ...[
              _defaultIcon(),
            ],

            const SizedBox(height: AppSpacing.xxl),

            // Title
            Text(
              title ?? AppStrings.somethingWentWrong,
              style: AppTextStyles.headlineSmall(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
              textAlign: TextAlign.center,
            ),

            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle!,
                style: AppTextStyles.bodyMedium(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
                textAlign: TextAlign.center,
              ),
            ],

            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                text: retryText ?? AppStrings.retry,
                onPressed: onRetry,
                width: 160,
                height: AppSpacing.buttonHeightSm,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _defaultIcon() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.error.withAlpha(20),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon ?? Icons.error_outline_rounded,
        size: 40,
        color: AppColors.error.withAlpha(180),
      ),
    );
  }
}
