import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

/// Shrinks [child] a little while a finger is on it, so that a tap can be
/// felt. For buttons; cards use PressableCard, which does the same.
///
/// Not when the user switched animations off on the phone.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.97,
  });

  final Widget child;

  /// False = stays as it is, e.g. for a disabled button.
  final bool enabled;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _isPressed = false;

  void _press(bool isPressed) {
    if (_isPressed != isPressed) setState(() => _isPressed = isPressed);
  }

  @override
  Widget build(BuildContext context) {
    final canMove = !MediaQuery.disableAnimationsOf(context);
    final pressed = _isPressed && widget.enabled && canMove;

    // A Listener, not a GestureDetector: it sees the finger without taking
    // the tap away from the button inside.
    return Listener(
      onPointerDown: (_) => _press(true),
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      child: AnimatedScale(
        scale: pressed ? widget.scale : 1,
        duration: AppSpacing.durationFast,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
