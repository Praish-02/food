import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// A small badge widget — used for cart count, notification count, etc.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.count,
    this.color,
    this.textColor,
    this.size = 20,
    this.showZero = false,
  });

  final int count;
  final Color? color;
  final Color? textColor;
  final double size;
  final bool showZero;

  @override
  Widget build(BuildContext context) {
    if (count <= 0 && !showZero) return const SizedBox.shrink();

    final displayText = count > 99 ? '99+' : '$count';

    return Container(
      constraints: BoxConstraints(
        minWidth: size,
        minHeight: size,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color ?? AppColors.highlight,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      alignment: Alignment.center,
      child: Text(
        displayText,
        style: AppTextStyles.badge(color: textColor ?? AppColors.onHighlight),
      ),
    );
  }
}
