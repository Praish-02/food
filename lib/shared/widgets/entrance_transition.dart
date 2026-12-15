import 'package:flutter/material.dart';

/// Fades [child] in while it rises a little into place.
///
/// It moves while [animation] goes from [start] to [end] (both 0 to 1), so
/// that several things driven by one animation come in one after the other.
class EntranceTransition extends StatelessWidget {
  const EntranceTransition({
    super.key,
    required this.animation,
    required this.child,
    this.start = 0,
    this.end = 1,
  });

  final Animation<double> animation;
  final Widget child;
  final double start;
  final double end;

  @override
  Widget build(BuildContext context) {
    final curve = CurveTween(
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation.drive(curve),
      child: SlideTransition(
        position: animation.drive(
          Tween(begin: const Offset(0, 0.08), end: Offset.zero).chain(curve),
        ),
        child: child,
      ),
    );
  }
}
