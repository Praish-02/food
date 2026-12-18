import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../theme/app_shadows.dart';

/// Handy extensions on [BuildContext] to avoid repetitive Theme.of(context) calls.
extension ContextExtensions on BuildContext {
  // ── Theme ────────────────────────────────────────────────────────
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  bool get isDark => theme.brightness == Brightness.dark;

  // ── Media Query ──────────────────────────────────────────────────
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);
  double get bottomInset => MediaQuery.viewInsetsOf(this).bottom;

  /// True if the screen width >= 600 (tablet-like)
  bool get isWideScreen => screenWidth >= 600;

  // ── Adaptive Colors ──────────────────────────────────────────────
  Color get accentColor =>
      isDark ? AppColors.accentDark : AppColors.accentLight;
  Color get onAccentColor =>
      isDark ? AppColors.onAccentDark : AppColors.onAccentLight;
  Color get accentTextColor =>
      isDark ? AppColors.accentTextDark : AppColors.accentTextLight;
  Color get priceColor =>
      isDark ? AppColors.textPrimaryDark : AppColors.accentTextLight;
  Color get headerColor =>
      isDark ? AppColors.headerDark : AppColors.headerLight;
  Color get onHeaderColor =>
      isDark ? AppColors.onHeaderDark : AppColors.onHeaderLight;
  Color get onHeaderMutedColor =>
      isDark ? AppColors.onHeaderMutedDark : AppColors.onHeaderMutedLight;

  /// The phone's clock and battery on the header: dark on the light pink,
  /// white on the dark charcoal.
  SystemUiOverlayStyle get headerOverlayStyle =>
      isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
  Color get tintColor => isDark ? AppColors.tintDark : AppColors.tintLight;
  Color get backgroundColor =>
      isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
  Color get cardColor => isDark ? AppColors.cardDark : AppColors.cardLight;

  /// Text fields and the search bar: a step above a card at night.
  Color get surfaceColor =>
      isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
  Color get textPrimaryColor =>
      isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
  Color get textSecondaryColor =>
      isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
  Color get borderColor =>
      isDark ? AppColors.borderDark : AppColors.borderLight;
  Color get disabledColor =>
      isDark ? AppColors.disabledDark : AppColors.disabledLight;
  Color get onDisabledColor =>
      isDark ? AppColors.onDisabledDark : AppColors.onDisabledLight;
  List<BoxShadow> get cardShadow =>
      isDark ? AppShadows.cardDark : AppShadows.cardLight;
  List<BoxShadow> get bannerShadow =>
      isDark ? AppShadows.bannerDark : AppShadows.bannerLight;
  Color get shimmerBaseColor =>
      isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBase;
  Color get shimmerHighlightColor =>
      isDark ? AppColors.shimmerHighlightDark : AppColors.shimmerHighlight;

  // ── Snackbar Helpers ─────────────────────────────────────────────
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : null,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.white, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
