import 'package:flutter/material.dart';

/// Consistent spacing, radius, and animation duration values.
class AppSpacing {
  AppSpacing._();

  // ─── Spacing ────────────────────────────────────────────────────
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
  static const double huge = 40.0;
  static const double massive = 48.0;
  static const double giant = 64.0;

  // ─── Padding presets ────────────────────────────────────────────
  static const EdgeInsets paddingAllSm = EdgeInsets.all(sm);
  static const EdgeInsets paddingAllMd = EdgeInsets.all(md);
  static const EdgeInsets paddingAllLg = EdgeInsets.all(lg);
  static const EdgeInsets paddingAllXl = EdgeInsets.all(xl);
  static const EdgeInsets paddingAllXxl = EdgeInsets.all(xxl);

  static const EdgeInsets paddingHorizontalLg =
      EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets paddingHorizontalXl =
      EdgeInsets.symmetric(horizontal: xl);
  static const EdgeInsets paddingHorizontalXxl =
      EdgeInsets.symmetric(horizontal: xxl);

  static const EdgeInsets paddingVerticalSm =
      EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets paddingVerticalMd =
      EdgeInsets.symmetric(vertical: md);
  static const EdgeInsets paddingVerticalLg =
      EdgeInsets.symmetric(vertical: lg);

  /// Standard screen padding (horizontal + top safe area accounted by Scaffold)
  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: lg, vertical: sm);

  // ─── Border Radius ──────────────────────────────────────────────
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusXxl = 24.0;
  static const double radiusRound = 100.0;

  static final BorderRadius borderRadiusXs =
      BorderRadius.circular(radiusXs);
  static final BorderRadius borderRadiusSm =
      BorderRadius.circular(radiusSm);
  static final BorderRadius borderRadiusMd =
      BorderRadius.circular(radiusMd);
  static final BorderRadius borderRadiusLg =
      BorderRadius.circular(radiusLg);
  static final BorderRadius borderRadiusXl =
      BorderRadius.circular(radiusXl);
  static final BorderRadius borderRadiusXxl =
      BorderRadius.circular(radiusXxl);
  static final BorderRadius borderRadiusRound =
      BorderRadius.circular(radiusRound);

  // ─── Elevation / Shadow ─────────────────────────────────────────
  static const double elevationNone = 0.0;
  static const double elevationSm = 2.0;
  static const double elevationMd = 4.0;
  static const double elevationLg = 8.0;
  static const double elevationXl = 12.0;

  // ─── Icon Sizes ─────────────────────────────────────────────────
  static const double iconSm = 16.0;
  static const double iconMd = 20.0;
  static const double iconLg = 24.0;
  static const double iconXl = 28.0;
  static const double iconXxl = 32.0;
  static const double iconHuge = 48.0;
  static const double iconGiant = 64.0;

  // ─── Image / Avatar Sizes ──────────────────────────────────────
  static const double avatarSm = 32.0;
  static const double avatarMd = 48.0;
  static const double avatarLg = 64.0;
  static const double avatarXl = 80.0;

  static const double thumbnailSm = 60.0;
  static const double thumbnailMd = 80.0;
  static const double thumbnailLg = 120.0;

  static const double cardImageHeight = 160.0;
  static const double bannerHeight = 200.0;

  // ─── Home screen ───────────────────────────────────────────────
  static const double bannerPictureWidth = 150.0;
  static const double bannerSkeletonHeight = 150.0;
  static const double dishCardWidth = 168.0;
  static const double dishCardImageHeight = 110.0;
  static const double dishCardSkeletonHeight = 250.0;

  // ─── Component Sizes ───────────────────────────────────────────
  static const double buttonHeight = 52.0;
  static const double buttonHeightSm = 40.0;
  static const double inputHeight = 52.0;
  static const double appBarHeight = 56.0;
  static const double bottomBarHeight = 64.0;
  static const double chipHeight = 36.0;
  static const double tabLineHeight = 3.0;
  static const double addressCardSkeletonHeight = 170.0;
  static const double orderCardSkeletonHeight = 120.0;
  static const double orderSkeletonHeight = 220.0;

  // ─── Animation Durations ───────────────────────────────────────
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationMedium = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationPage = Duration(milliseconds: 350);
}
