import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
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

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? AppSpacing.buttonHeight;
    final effectiveRadius = borderRadius ?? AppSpacing.radiusMd;
    final enabled = isEnabled && !isLoading && onPressed != null;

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
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          disabledBackgroundColor: AppColors.primary.withAlpha(100),
          disabledForegroundColor: AppColors.textOnPrimary.withAlpha(150),
          elevation: enabled ? 2 : 0,
          shadowColor: AppColors.primary.withAlpha(80),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(effectiveRadius),
          ),
        ),
        child: _buildChild(),
      ),
    );
  }

  Widget _buildChild() {
    if (isLoading) {
      return const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: AppColors.white,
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
      style: AppTextStyles.button(
        color: AppColors.textOnPrimary,
      ).copyWith(fontSize: fontSize),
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
        gradient: enabled ? AppColors.primaryGradient : null,
        color: enabled ? null : AppColors.primary.withAlpha(100),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppColors.primary.withAlpha(60),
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
                        style: AppTextStyles.button().copyWith(fontSize: fontSize),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
