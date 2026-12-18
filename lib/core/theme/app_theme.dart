import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import 'app_text_styles.dart';

/// How Flutter's own widgets (buttons, chips, text fields, ...) look.
/// Light and dark are built in the same way, only with other colours.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    Color pick(Color light, Color dark) => isDark ? dark : light;

    final accent = pick(AppColors.accentLight, AppColors.accentDark);
    final onAccent = pick(AppColors.onAccentLight, AppColors.onAccentDark);
    final accentText =
        pick(AppColors.accentTextLight, AppColors.accentTextDark);
    final header = pick(AppColors.headerLight, AppColors.headerDark);
    final onHeader = pick(AppColors.onHeaderLight, AppColors.onHeaderDark);
    final card = pick(AppColors.cardLight, AppColors.cardDark);
    final surface = pick(AppColors.surfaceLight, AppColors.surfaceDark);
    final text = pick(AppColors.textPrimaryLight, AppColors.textPrimaryDark);
    final textSecondary =
        pick(AppColors.textSecondaryLight, AppColors.textSecondaryDark);
    final border = pick(AppColors.borderLight, AppColors.borderDark);

    OutlineInputBorder fieldBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          borderSide: BorderSide(color: color, width: width),
        );
    final buttonShape =
        RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusMd);
    const buttonSize = Size(double.infinity, AppSpacing.buttonHeight);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accentLight,
        brightness: brightness,
        primary: accent,
        onPrimary: onAccent,
        secondary: AppColors.highlight,
        onSecondary: AppColors.onHighlight,
        error: AppColors.error,
        surface: card,
        onSurface: text,
        onSurfaceVariant: textSecondary,
      ),
      scaffoldBackgroundColor:
          pick(AppColors.backgroundLight, AppColors.backgroundDark),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData(brightness: brightness).textTheme,
      ).apply(bodyColor: text, displayColor: text),

      // ── App Bar ── the header's colour: blush pink, or charcoal at night
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: header,
        foregroundColor: onHeader,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        // The phone's clock: dark on the pink, white on the charcoal.
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        titleTextStyle: AppTextStyles.headlineSmall(color: onHeader),
        iconTheme: IconThemeData(color: onHeader, size: AppSpacing.iconLg),
      ),

      // ── Card ── a thin line in dark mode. The shadow is drawn by the
      // widgets (PressableCard, ShadowCard): soft rose by day, see
      // app_shadows.dart. Material's own shadow is grey.
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: AppColors.shadow,
        surfaceTintColor: Colors.transparent,
        color: card,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
          side: isDark ? BorderSide(color: border) : BorderSide.none,
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Buttons ──
      // PrimaryButton and SecondaryButton add a shadow and a press
      // animation; these are for Flutter's own buttons, e.g. in dialogs.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: onAccent,
          disabledBackgroundColor:
              pick(AppColors.disabledLight, AppColors.disabledDark),
          disabledForegroundColor:
              pick(AppColors.onDisabledLight, AppColors.onDisabledDark),
          elevation: 0,
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: AppTextStyles.button(),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: onAccent,
          shape: buttonShape,
          textStyle: AppTextStyles.button(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentText,
          disabledForegroundColor:
              pick(AppColors.onDisabledLight, AppColors.onDisabledDark),
          minimumSize: buttonSize,
          side: BorderSide(color: accent, width: 1.5),
          shape: buttonShape,
          textStyle: AppTextStyles.button(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentText,
          textStyle: AppTextStyles.labelLarge(),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: onAccent,
        elevation: AppSpacing.elevationMd,
        shape: buttonShape,
      ),

      // ── Text fields ──
      // White by day; at night a step above the cards they are on.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: AppTextStyles.bodyMedium(color: textSecondary),
        border: fieldBorder(border),
        enabledBorder: fieldBorder(border),
        // A locked field, like the phone number on Edit Profile: the same
        // frame, not a darker one.
        disabledBorder: fieldBorder(border),
        focusedBorder: fieldBorder(accent, 1.5),
        errorBorder: fieldBorder(AppColors.error, 1.5),
        focusedErrorBorder: fieldBorder(AppColors.error, 1.5),
        errorStyle: AppTextStyles.bodySmall(
          color: pick(AppColors.error, AppColors.errorTextDark),
        ),
      ),

      // ── Chips ── an active chip is filled with the accent
      chipTheme: ChipThemeData(
        backgroundColor: pick(AppColors.tintLight, AppColors.surfaceDark),
        selectedColor: accent,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusSm),
        labelStyle: AppTextStyles.labelMedium(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected) ? onAccent : text,
          ),
        ),
        checkmarkColor: onAccent,
        deleteIconColor: onAccent, // only active chips can be removed
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),

      // ── Bottom Navigation ── the line and shadow above it are drawn in
      // main_shell.dart
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card,
        selectedItemColor: pick(accentText, accent),
        unselectedItemColor: textSecondary,
        selectedLabelStyle: AppTextStyles.labelMedium()
            .copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: AppTextStyles.labelMedium(),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showUnselectedLabels: true,
      ),

      // ── Lists ──
      listTileTheme: ListTileThemeData(
        titleTextStyle: AppTextStyles.bodyLarge(color: text),
      ),

      // ── Sheets, dialogs and messages ──
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        dragHandleColor: border,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        // At night a soft rose glow, like the cards.
        shadowColor: isDark ? accent.withAlpha(110) : null,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusXl,
          side: isDark ? BorderSide(color: border) : BorderSide.none,
        ),
        titleTextStyle: AppTextStyles.headlineSmall(color: text),
        contentTextStyle: AppTextStyles.bodyMedium(color: textSecondary),
      ),
      // Near black by day; at night a raised charcoal, so it stands out
      // from the page without a white flash.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: pick(AppColors.textPrimaryLight, AppColors.surfaceDark),
        contentTextStyle: AppTextStyles.bodyMedium(color: AppColors.white),
        actionTextColor: pick(AppColors.accentDark, AppColors.accentTextDark),
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusMd,
          side: isDark ? BorderSide(color: border) : BorderSide.none,
        ),
        behavior: SnackBarBehavior.floating,
      ),

      // ── Small things ──
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 0),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
    );
  }
}
