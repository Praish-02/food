import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Shadows for things that should stand out from the page. In a widget, use
/// `context.cardShadow` for a card (see context_extensions.dart).
class AppShadows {
  AppShadows._();

  /// Under a card that floats on the page: a close, sharp shadow where it
  /// meets the page and a wide, soft one that lifts it.
  static const List<BoxShadow> cardLight = [
    BoxShadow(
      color: AppColors.shadowNear,
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: AppColors.shadowFar,
      blurRadius: 20,
      spreadRadius: -2,
      offset: Offset(0, 8),
    ),
  ];

  /// In dark mode a card has a border as well: the shadow only adds depth.
  static const List<BoxShadow> cardDark = [
    BoxShadow(
      color: AppColors.shadowBlack,
      blurRadius: 16,
      offset: Offset(0, 6),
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
