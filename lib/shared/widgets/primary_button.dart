import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';

/// Primary CTA button — used for "Send OTP", "Place Order", etc.
/// Supports loading state, disabled state, icon prefix, and gradient option.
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

    return SizedBox(
      width: width ?? double.infinity,
      height: effectiveHeight,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background.withAlpha(100),
          disabledForegroundColor: foreground.withAlpha(150),
          elevation: enabled ? 2 : 0,
          shadowColor: background.withAlpha(80),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(effectiveRadius),
          ),
        ),
        // FittedBox: smaller instead of cut off when there is no room.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: _buildChild(foreground),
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
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: enabled ? AppColors.accentGradient : null,
        color: enabled ? null : context.accentColor.withAlpha(100),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: context.accentColor.withAlpha(60),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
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
