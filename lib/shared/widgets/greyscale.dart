import 'package:flutter/widgets.dart';

/// Takes the colour out of a picture: for a closed restaurant or a sold-out
/// dish. With [enabled] false it shows [child] as it is.
class Greyscale extends StatelessWidget {
  const Greyscale({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  static const _filter = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return ColorFiltered(colorFilter: _filter, child: child);
  }
}
