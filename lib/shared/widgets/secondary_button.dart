import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';

/// Secondary / outline button — used for "Skip as Guest", "Cancel", etc.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.color,
    this.width,
    this.height,
    this.borderRadius,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final IconData? icon;
  final Color? color;
  final double? width;
  final double? height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? context.accentTextColor;
    final enabled = isEnabled && !isLoading && onPressed != null;

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? AppSpacing.buttonHeight,
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: effectiveColor,
          side: BorderSide(
            color: enabled ? effectiveColor : effectiveColor.withAlpha(80),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(borderRadius ?? AppSpacing.radiusMd),
          ),
        ),
        // FittedBox: smaller instead of cut off when there is no room.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: _buildChild(effectiveColor, enabled),
        ),
      ),
    );
  }

  Widget _buildChild(Color effectiveColor, bool enabled) {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: effectiveColor,
        ),
      );
    }

    final textColor = enabled ? effectiveColor : effectiveColor.withAlpha(120);

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: textColor),
          const SizedBox(width: AppSpacing.sm),
          Text(text, style: AppTextStyles.button(color: textColor)),
        ],
      );
    }

    return Text(text, style: AppTextStyles.button(color: textColor));
  }
}
