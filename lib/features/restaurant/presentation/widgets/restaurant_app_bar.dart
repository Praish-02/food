import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import 'restaurant_back_button.dart';

/// The cover picture, which becomes a normal app bar with the restaurant's
/// name while scrolling down. Goes in a CustomScrollView.
class RestaurantAppBar extends StatelessWidget {
  const RestaurantAppBar({
    super.key,
    required this.name,
    required this.coverImage,
  });

  final String name;
  final String? coverImage;

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColor;

    return SliverAppBar(
      pinned: true,
      expandedHeight: AppSpacing.bannerHeight,
      leading: const RestaurantBackButton(),
      title: _NameWhenCollapsed(name: name),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            AppCachedImage(imageUrl: coverImage),
            // Keeps the phone's clock and battery readable on any picture.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: const Alignment(0, -0.5), // the top quarter
                  colors: [surface.withAlpha(200), surface.withAlpha(0)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NameWhenCollapsed extends StatelessWidget {
  const _NameWhenCollapsed({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    // SliverAppBar tells everything inside it whether it is collapsed.
    final bar =
        context.dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    return AnimatedOpacity(
      opacity: bar?.isScrolledUnder ?? false ? 1 : 0,
      duration: AppSpacing.durationFast,
      child: Text(name),
    );
  }
}
