import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import 'secondary_button.dart';
import 'state_illustration.dart';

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
    // The halo is a little bigger than the old circle was.
    final illustration = StateIllustration(
      icon: icon ?? Icons.inbox_outlined,
      size: iconSize * 1.4,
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
                width: iconSize * 1.5,
                height: iconSize * 1.5,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => illustration,
              )
            else
              illustration,
            SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xxl),
            StateText(title: title, subtitle: subtitle),
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              SecondaryButton(
                text: actionText!,
                onPressed: onAction,
                width: 220,
                height: AppSpacing.buttonHeightSm + AppSpacing.sm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
