import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Things next to each other that scroll sideways. All get the height of the
/// highest one.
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
      clipBehavior: Clip.none, // keeps the shadow of the cards
      padding: AppSpacing.cardMarginHorizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: children,
        ),
      ),
    );
  }
}
