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

  // ─── Cards on a page ────────────────────────────────────────────
  /// Between the edge of the screen and a card: small, so that cards are
  /// almost as wide as the screen. Text that isn't in a card, such as a
  /// heading, stays [lg] from the edge, in line with the text in the cards.
  static const double cardMargin = sm;
  static const EdgeInsets cardMarginHorizontal =
      EdgeInsets.symmetric(horizontal: cardMargin);

  /// Around a list of cards.
  static const EdgeInsets pagePadding =
      EdgeInsets.symmetric(horizontal: cardMargin, vertical: md);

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

  /// The rounded bottom of the Home header and of a restaurant's cover.
  /// Other bars at the top of a screen are square.
  static const BorderRadius headerBorderRadius =
      BorderRadius.vertical(bottom: Radius.circular(radiusXl));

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
  /// The food picture next to the big heading.
  static const double homePictureSize = 150.0;

  /// The part of that picture that takes room next to the heading. The rest
  /// goes over the edge of the screen.
  static const double homePictureRoom = 110.0;

  /// The square picture of a category, and the room for its name below.
  static const double categoryTileSize = 64.0;
  static const double categoryTileWidth = 76.0;

  static const double dishCardWidth = 220.0;
  static const double dishCardImageHeight = 124.0;
  static const double dishCardSkeletonHeight = 220.0;

  // ─── Offers & news ─────────────────────────────────────────────
  static const double offerSkeletonHeight = 120.0;

  // ─── Restaurant menu ───────────────────────────────────────────
  /// The picture on the right of a dish in the menu.
  static const double menuRowPictureWidth = 120.0;

  /// A dish in the menu is never lower than this, so that its picture isn't
  /// a thin strip.
  static const double menuRowMinHeight = 140.0;

  /// The box with the rating on the restaurant's card.
  static const double ratingBoxMaxWidth = 120.0;
  static const double restaurantInfoSkeletonHeight = 190.0;

  // ─── Component Sizes ───────────────────────────────────────────
  static const double buttonHeight = 52.0;
  static const double buttonHeightSm = 40.0;
  static const double inputHeight = 52.0;
  static const double appBarHeight = 56.0;
  static const double bottomBarHeight = 64.0;
  static const double chipHeight = 36.0;

  /// The tinted square with an icon at the start of a row in a list.
  static const double listIconBox = 40.0;
  static const double tabLineHeight = 3.0;
  static const double addressCardSkeletonHeight = 170.0;
  static const double orderSkeletonHeight = 220.0;

  // ─── Animation Durations ───────────────────────────────────────
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationMedium = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationPage = Duration(milliseconds: 350);
}
