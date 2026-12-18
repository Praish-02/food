import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/network/api_exception.dart';
import 'primary_button.dart';
import 'state_illustration.dart';

/// Error state widget — shown on API errors, no internet, timeouts, etc.
/// A picture, a title that says what kind of problem it is, the message
/// itself (with the error code when there is one) and a Retry button.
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
  /// The title says whose problem it is: the connection, or the server.
  factory ErrorState.from(Object? error, {VoidCallback? onRetry}) {
    final apiError = error is ApiException ? error : null;
    final (title, icon) = switch (apiError) {
      ApiException(isNetworkError: true) => (
          AppStrings.connectionProblem,
          Icons.wifi_off_rounded,
        ),
      ApiException(isServerError: true) => (
          AppStrings.serverUnavailableTitle,
          Icons.cloud_off_rounded,
        ),
      _ => (AppStrings.somethingWentWrong, Icons.error_outline_rounded),
    };
    return ErrorState(
      title: title,
      subtitle: apiError?.message,
      icon: icon,
      onRetry: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final illustration = StateIllustration(
      icon: icon ?? Icons.error_outline_rounded,
      size: compact ? 88 : 112,
    );

    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imagePath != null)
              Image.asset(
                imagePath!,
                width: 120,
                height: 120,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => illustration,
              )
            else
              illustration,
            const SizedBox(height: AppSpacing.xxl),
            StateText(
              title: title ?? AppStrings.somethingWentWrong,
              subtitle: subtitle,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                text: retryText ?? AppStrings.retry,
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
                width: 180,
                height: AppSpacing.buttonHeightSm + AppSpacing.sm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
