import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';

/// A card that floats on the page: rounded corners, a soft shadow and a thin
/// border. What is inside is cut off at the corners, so a picture can go
/// right up to the edge.
class ShadowCard extends StatelessWidget {
  const ShadowCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = AppSpacing.radiusLg,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;

  /// The same look for a long list in a CustomScrollView: give this to a
  /// DecoratedSliver around it. The rows are not cut off at the corners.
  static BoxDecoration sliverDecoration(
    BuildContext context, {
    double radius = AppSpacing.radiusLg,
  }) =>
      BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: context.cardShadow,
        border: Border.all(color: _borderColor(context)),
      );

  /// Fainter in light mode, where the shadow already sets the card apart.
  static Color _borderColor(BuildContext context) => context.isDark
      ? context.borderColor
      : context.borderColor.withAlpha(160);

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);

    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: borderRadius,
        boxShadow: context.cardShadow,
      ),
      // In front of what is inside, so that the border goes all the way
      // round, also over a picture.
      foregroundDecoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(color: _borderColor(context)),
      ),
      child: child,
    );
  }
}
