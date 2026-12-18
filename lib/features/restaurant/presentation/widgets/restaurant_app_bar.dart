import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import 'restaurant_back_button.dart';

/// The cover picture, which becomes a normal app bar with the restaurant's
/// name while scrolling down. Goes in a CustomScrollView. Black and white
/// while the restaurant is closed.
class RestaurantAppBar extends StatelessWidget {
  const RestaurantAppBar({
    super.key,
    required this.name,
    required this.coverImage,
    this.isOpen = true,
    this.tag,
  });

  final String name;
  final String? coverImage;
  final bool isOpen;

  /// The photo tag from the admin panel, e.g. "Free delivery", or null.
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final header = context.headerColor;

    return SliverAppBar(
      pinned: true,
      expandedHeight: AppSpacing.bannerHeight,
      leading: const RestaurantBackButton(),
      title: _NameWhenCollapsed(name: name),
      // Rounded at the bottom, unlike other bars. The shape doesn't cut off
      // the picture: that happens below, at whatever height it has now.
      shape: const RoundedRectangleBorder(
        borderRadius: AppSpacing.headerBorderRadius,
      ),
      flexibleSpace: ClipRRect(
        borderRadius: AppSpacing.headerBorderRadius,
        child: FlexibleSpaceBar(
          background: Stack(
            fit: StackFit.expand,
            children: [
              Greyscale(
                enabled: !isOpen,
                child: AppCachedImage(imageUrl: coverImage),
              ),
              // Keeps the phone's clock and battery readable on any picture.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: const Alignment(0, -0.5), // the top quarter
                    colors: [header.withAlpha(200), header.withAlpha(0)],
                  ),
                ),
              ),
              if (tag != null)
                Positioned(
                  left: 0,
                  right: AppSpacing.xxxl,
                  bottom: AppSpacing.xl,
                  child: PhotoRibbon(text: tag!),
                ),
            ],
          ),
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
