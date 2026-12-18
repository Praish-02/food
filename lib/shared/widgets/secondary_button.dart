import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'press_scale.dart';

/// Secondary / outline button — used for "Skip as Guest", "Cancel", etc.
/// The same size, corners and press animation as PrimaryButton. Disabled:
/// a grey line and grey text.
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
    // Busy is not the same as off: while loading it keeps its colour.
    final lineColor =
        enabled || isLoading ? effectiveColor : context.borderColor;

    return PressScale(
      enabled: enabled,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height ?? AppSpacing.buttonHeight,
        child: OutlinedButton(
          onPressed: enabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: effectiveColor,
            backgroundColor: context.cardColor,
            side: BorderSide(color: lineColor, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(borderRadius ?? AppSpacing.radiusMd),
            ),
          ),
          // FittedBox: smaller instead of cut off when there is no room.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _buildChild(context, effectiveColor, enabled),
          ),
        ),
      ),
    );
  }

  Widget _buildChild(BuildContext context, Color effectiveColor, bool enabled) {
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

    final textColor = enabled ? effectiveColor : context.onDisabledColor;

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
