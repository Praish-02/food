import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';

/// Styled icon button with optional badge.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = AppSpacing.iconLg,
    this.color,
    this.backgroundColor,
    this.badgeCount,
    this.tooltip,
    this.padding,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final double size;

  /// Null = the colour of the place it is in, e.g. white in an AppBar.
  final Color? color;
  final Color? backgroundColor;
  final int? badgeCount;
  final String? tooltip;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final count = badgeCount ?? 0;

    return IconButton(
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 9 ? '9+' : '$count'),
        textStyle: AppTextStyles.badge(),
        textColor: context.onAccentColor,
        backgroundColor: context.accentColor,
        child: Icon(icon, size: size),
      ),
      color: color,
      onPressed: onPressed,
      tooltip: tooltip,
      padding: padding ?? const EdgeInsets.all(AppSpacing.sm),
      style: backgroundColor != null
          ? IconButton.styleFrom(backgroundColor: backgroundColor)
          : null,
    );
  }
}
