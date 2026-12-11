import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';

/// Shimmer loading placeholder that adapts to light/dark mode.
class ShimmerLoader extends StatelessWidget {
  const ShimmerLoader({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Shimmer.fromColors(
      baseColor: context.shimmerBaseColor,
      highlightColor: context.shimmerHighlightColor,
      child: child,
    );
  }
}

/// Pre-built shimmer shapes for common use cases.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  final double width;
  final double height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(borderRadius ?? AppSpacing.radiusSm),
      ),
    );
  }
}

/// Shimmer placeholder for a restaurant card.
class ShimmerRestaurantCard extends StatelessWidget {
  const ShimmerRestaurantCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerBox(
              width: double.infinity,
              height: AppSpacing.cardImageHeight,
              borderRadius: AppSpacing.radiusMd,
            ),
            const SizedBox(height: AppSpacing.md),
            const ShimmerBox(width: 200, height: 16),
            const SizedBox(height: AppSpacing.sm),
            const ShimmerBox(width: 140, height: 12),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const ShimmerBox(width: 60, height: 12),
                const SizedBox(width: AppSpacing.md),
                const ShimmerBox(width: 80, height: 12),
                const SizedBox(width: AppSpacing.md),
                const ShimmerBox(width: 60, height: 12),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer placeholder for a menu item tile.
class ShimmerMenuItemTile extends StatelessWidget {
  const ShimmerMenuItemTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  ShimmerBox(width: 160, height: 14),
                  SizedBox(height: AppSpacing.sm),
                  ShimmerBox(width: 80, height: 14),
                  SizedBox(height: AppSpacing.sm),
                  ShimmerBox(width: 220, height: 10),
                  SizedBox(height: AppSpacing.xs),
                  ShimmerBox(width: 180, height: 10),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            const ShimmerBox(
              width: AppSpacing.thumbnailMd,
              height: AppSpacing.thumbnailMd,
              borderRadius: AppSpacing.radiusMd,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer list: repeats a shimmer card [count] times.
class ShimmerList extends StatelessWidget {
  const ShimmerList({
    super.key,
    required this.itemBuilder,
    this.count = 5,
    this.scrollDirection = Axis.vertical,
    this.padding,
  });

  final Widget Function(BuildContext, int) itemBuilder;
  final int count;
  final Axis scrollDirection;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: count,
      scrollDirection: scrollDirection,
      padding: padding ?? EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: itemBuilder,
    );
  }
}
