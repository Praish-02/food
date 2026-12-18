import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';
import 'press_scale.dart';

/// Primary CTA button — used for "Send OTP", "Place Order", "Retry", etc.
/// Rose, with a soft shadow in its own colour, and it shrinks a little while
/// pressed. Disabled: grey. Loading: keeps its colour and shows a spinner.
/// Also an icon in front, and a gradient option.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.useGradient = false,
    this.width,
    this.height,
    this.fontSize,
    this.borderRadius,
    this.color,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final IconData? icon;
  final bool useGradient;
  final double? width;
  final double? height;
  final double? fontSize;
  final double? borderRadius;

  /// Instead of the accent, with white letters, e.g. red for Delete.
  /// Not for [useGradient].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? AppSpacing.buttonHeight;
    final effectiveRadius = borderRadius ?? AppSpacing.radiusMd;
    final enabled = isEnabled && !isLoading && onPressed != null;
    final background = color ?? context.accentColor;
    final foreground = color == null ? context.onAccentColor : AppColors.white;
    // Busy is not the same as off: while loading it keeps its colour.
    final offBackground = isLoading ? background : context.disabledColor;
    final offForeground = isLoading ? foreground : context.onDisabledColor;

    if (useGradient) {
      return _GradientButton(
        text: text,
        onPressed: enabled ? onPressed : null,
        isLoading: isLoading,
        icon: icon,
        width: width,
        height: effectiveHeight,
        fontSize: fontSize,
        borderRadius: effectiveRadius,
        enabled: enabled,
      );
    }

    return PressScale(
      enabled: enabled,
      child: Container(
        width: width ?? double.infinity,
        height: effectiveHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(effectiveRadius),
          boxShadow: enabled ? AppShadows.button(background) : null,
        ),
        child: ElevatedButton(
          onPressed: enabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            disabledBackgroundColor: offBackground,
            disabledForegroundColor: offForeground,
            elevation: 0, // the shadow above, in the button's own colour
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(effectiveRadius),
            ),
          ),
          // FittedBox: smaller instead of cut off when there is no room.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _buildChild(enabled ? foreground : offForeground),
          ),
        ),
      ),
    );
  }

  Widget _buildChild(Color foreground) {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: foreground,
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Text(text, style: AppTextStyles.button()),
        ],
      );
    }

    return Text(
      text,
      style: AppTextStyles.button().copyWith(fontSize: fontSize),
    );
  }
}

/// Internal gradient variant of [PrimaryButton].
class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.text,
    required this.onPressed,
    required this.isLoading,
    required this.icon,
    required this.width,
    required this.height,
    required this.fontSize,
    required this.borderRadius,
    required this.enabled,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;
  final double? fontSize;
  final double borderRadius;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      enabled: enabled,
      child: _build(context),
    );
  }

  Widget _build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: enabled || isLoading ? AppColors.accentGradient : null,
        color: enabled || isLoading ? null : context.disabledColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: enabled ? AppShadows.button(context.accentColor) : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.white,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: AppColors.white, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Text(
                        text,
                        style: AppTextStyles.button(color: AppColors.white)
                            .copyWith(fontSize: fontSize),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
