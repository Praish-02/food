import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Things next to each other that scroll sideways.
///
/// A Row instead of a ListView, because a sideways ListView needs a fixed
/// height, and then the text gets cut off when the user picks a larger font.
/// That's fine here: Django sends at most 10 cards.
class HorizontalRow extends StatelessWidget {
  const HorizontalRow({super.key, required this.children, this.physics});

  final List<Widget> children;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: physics,
      padding: AppSpacing.paddingHorizontalLg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: children,
      ),
    );
  }
}
