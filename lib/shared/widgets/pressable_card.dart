import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

/// A [Card] that shrinks a little while a finger is on it, so that a tap can
/// be felt. Without [onTap] it is a normal card.
class PressableCard extends StatefulWidget {
  const PressableCard({
    super.key,
    required this.child,
    required this.onTap,
    this.color,
    this.elevation,
    this.shape,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Null = the same as every other card (see cardTheme in app_theme.dart).
  final Color? color;
  final double? elevation;
  final ShapeBorder? shape;

  @override
  State<PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<PressableCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    // Some people switch animations off in the settings of their phone.
    final canMove = !MediaQuery.disableAnimationsOf(context);

    return AnimatedScale(
      scale: _isPressed && canMove ? 0.96 : 1,
      duration: AppSpacing.durationFast,
      child: Card(
        color: widget.color,
        elevation: widget.elevation,
        shape: widget.shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (isPressed) =>
              setState(() => _isPressed = isPressed),
          child: widget.child,
        ),
      ),
    );
  }
}
