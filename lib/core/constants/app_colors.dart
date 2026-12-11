import 'package:flutter/material.dart';

/// Centralised color palette for the app.
/// Use [AppColors.light] or [AppColors.dark] via the theme extensions,
/// or reference static constants directly where needed.
class AppColors {
  AppColors._();

  // ─── Brand Colors ───────────────────────────────────────────────
  static const Color primary = Color(0xFFE23744);
  static const Color primaryLight = Color(0xFFFF6B6B);
  static const Color primaryDark = Color(0xFFC62828);
  static const Color primarySurface = Color(0xFFFFF0F0);

  static const Color secondary = Color(0xFFFF9A3E);
  static const Color secondaryLight = Color(0xFFFFBE76);
  static const Color secondaryDark = Color(0xFFE07C00);

  static const Color accent = Color(0xFF2ECC71);
  static const Color accentDark = Color(0xFF27AE60);

  // ─── Semantic Colors ────────────────────────────────────────────
  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  // ─── Neutral Palette ────────────────────────────────────────────
  static const Color black = Color(0xFF1A1A2E);
  static const Color darkGrey = Color(0xFF3D3D56);
  static const Color grey = Color(0xFF6E6E82);
  static const Color mediumGrey = Color(0xFF9E9EB8);
  static const Color lightGrey = Color(0xFFD1D1E0);
  static const Color paleGrey = Color(0xFFF0F0F7);
  static const Color offWhite = Color(0xFFF8F8FC);
  static const Color white = Color(0xFFFFFFFF);

  // ─── Background & Surface (Light) ──────────────────────────────
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);

  // ─── Background & Surface (Dark) ───────────────────────────────
  static const Color backgroundDark = Color(0xFF121218);
  static const Color surfaceDark = Color(0xFF1E1E2C);
  static const Color cardDark = Color(0xFF262636);

  // ─── Text Colors (Light) ───────────────────────────────────────
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF6E6E82);
  static const Color textTertiaryLight = Color(0xFF9E9EB8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ─── Text Colors (Dark) ────────────────────────────────────────
  static const Color textPrimaryDark = Color(0xFFF0F0F7);
  static const Color textSecondaryDark = Color(0xFF9E9EB8);
  static const Color textTertiaryDark = Color(0xFF6E6E82);

  // ─── Misc ──────────────────────────────────────────────────────
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);
  static const Color shimmerBaseDark = Color(0xFF2A2A3A);
  static const Color shimmerHighlightDark = Color(0xFF3A3A4A);
  static const Color divider = Color(0xFFE8E8F0);
  static const Color dividerDark = Color(0xFF2E2E3E);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);
  static const Color rating = Color(0xFFFFB800);
  static const Color vegGreen = Color(0xFF0F8A65);
  static const Color nonVegRed = Color(0xFFE23744);

  /// Gradient used on splash, onboarding, and primary CTAs.
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFFFF6B6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkOverlayGradient = LinearGradient(
    colors: [Colors.transparent, Color(0xCC000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
