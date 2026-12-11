import 'package:flutter/material.dart';

/// Extensions on [Widget] for common layout patterns.
extension WidgetExtensions on Widget {
  /// Wraps the widget in [Padding] with the given [EdgeInsets].
  Widget padded(EdgeInsets padding) => Padding(padding: padding, child: this);

  /// Wraps the widget in [Padding] with symmetric values.
  Widget paddedSymmetric({double horizontal = 0, double vertical = 0}) =>
      Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontal,
          vertical: vertical,
        ),
        child: this,
      );

  /// Wraps the widget in [Padding] with all-sides value.
  Widget paddedAll(double value) =>
      Padding(padding: EdgeInsets.all(value), child: this);

  /// Wraps in a [SliverToBoxAdapter] for use in slivers.
  Widget get asSliver => SliverToBoxAdapter(child: this);

  /// Wraps in [Center].
  Widget get centered => Center(child: this);

  /// Wraps in [Expanded] with the given flex.
  Widget expanded({int flex = 1}) => Expanded(flex: flex, child: this);

  /// Wraps in [Flexible].
  Widget flexible({int flex = 1, FlexFit fit = FlexFit.loose}) =>
      Flexible(flex: flex, fit: fit, child: this);

  /// Wraps in a [SizedBox] with fixed width/height.
  Widget sized({double? width, double? height}) =>
      SizedBox(width: width, height: height, child: this);

  /// Wraps in a [ClipRRect] with the given radius.
  Widget clipped(double radius) =>
      ClipRRect(borderRadius: BorderRadius.circular(radius), child: this);

  /// Wraps in an [Opacity] widget.
  Widget withOpacity(double opacity) => Opacity(opacity: opacity, child: this);

  /// Wraps in [Hero] with the given tag.
  Widget heroTag(String tag) => Hero(tag: tag, child: this);

  /// Wraps in [SafeArea].
  Widget get safeArea => SafeArea(child: this);

  /// Wraps in a [Material] with no elevation (for ink effects on non-Material ancestors).
  Widget withMaterial({Color color = Colors.transparent}) =>
      Material(color: color, child: this);
}

/// Extensions on [num] for quick SizedBox gaps.
extension NumSpacingExtensions on num {
  /// Horizontal gap: `16.w` gives `SizedBox(width: 16)`.
  SizedBox get w => SizedBox(width: toDouble());

  /// Vertical gap: `16.h` gives `SizedBox(height: 16)`.
  SizedBox get h => SizedBox(height: toDouble());
}
