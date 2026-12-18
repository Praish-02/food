import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Shadows for things that should stand out from the page. In a widget, use
/// `context.cardShadow` for a card (see context_extensions.dart).
class AppShadows {
  AppShadows._();

  /// Under a card that floats on the page: a close, sharp shadow where it
  /// meets the page, and a soft rose one that lifts it. Subtle on purpose:
  /// white cards with a hint of rose, not a glow.
  static const List<BoxShadow> cardLight = [
    BoxShadow(
      color: AppColors.shadowNear,
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: AppColors.shadowRose,
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  /// At night: a close dark shadow for depth, and a soft rose glow around
  /// the card, so that it seems lit up from below.
  static const List<BoxShadow> cardDark = [
    BoxShadow(
      color: AppColors.shadowBlack,
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: AppColors.glowRoseDark,
      blurRadius: 18,
      offset: Offset(0, 4),
    ),
  ];

  /// Under a promotional banner: like a card, a little deeper.
  static const List<BoxShadow> bannerLight = [
    BoxShadow(
      color: Color(0x24FF0342),
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
  ];
  static const List<BoxShadow> bannerDark = [
    BoxShadow(
      color: Color(0x47FF3465),
      blurRadius: 22,
      offset: Offset(0, 6),
    ),
  ];

  /// Above the bottom bar, the other way up from a card's.
  static const List<BoxShadow> barLight = [
    BoxShadow(
      color: AppColors.shadowNear,
      blurRadius: 12,
      offset: Offset(0, -2),
    ),
  ];
  static const List<BoxShadow> barDark = [
    BoxShadow(
      color: AppColors.glowRoseDark,
      blurRadius: 16,
      offset: Offset(0, -2),
    ),
  ];

  /// Under a rose button: its own colour, soft, so it seems to float.
  static List<BoxShadow> button(Color color) => [
        BoxShadow(
          color: color.withAlpha(56),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  /// Under a label or button on top of a picture, so that it can be read on
  /// any photo.
  static const List<BoxShadow> onPicture = [
    BoxShadow(
      color: AppColors.shadowBlack,
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];
}
