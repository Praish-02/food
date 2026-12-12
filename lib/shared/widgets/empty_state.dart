import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';

/// Empty state widget — shown when a list or page has no data.
/// Displays an icon or image, title, subtitle, and an optional action button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.imagePath,
    this.actionText,
    this.onAction,
    this.iconSize = 80,
    this.compact = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? imagePath;
  final String? actionText;
  final VoidCallback? onAction;
  final double iconSize;
  final bool compact;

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
                width: iconSize * 1.5,
                height: iconSize * 1.5,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _defaultIcon(context),
              ),
            ] else ...[
              _defaultIcon(context),
            ],

            SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xxl),

            // Title
            Text(
              title,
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

            if (actionText != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              TextButton(
                onPressed: onAction,
                child: Text(
                  actionText!,
                  style: AppTextStyles.labelLarge(color: context.accentTextColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _defaultIcon(BuildContext context) {
    return Container(
      width: iconSize,
      height: iconSize,
      decoration: BoxDecoration(
        color: context.accentColor.withAlpha(30),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon ?? Icons.inbox_outlined,
        size: iconSize * 0.5,
        color: context.accentColor,
      ),
    );
  }
}
