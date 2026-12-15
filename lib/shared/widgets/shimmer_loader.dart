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
        // Where the real card is.
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardMargin,
          vertical: AppSpacing.sm,
        ),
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

/// Shimmer placeholder for a menu item row. As wide as it is allowed to be.
class ShimmerMenuItemRow extends StatelessWidget {
  const ShimmerMenuItemRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerLoader(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          spacing: AppSpacing.lg,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  ShimmerBox(width: 160, height: 14),
                  ShimmerBox(width: double.infinity, height: 10),
                  ShimmerBox(width: 120, height: 10),
                  SizedBox(height: AppSpacing.md),
                  ShimmerBox(width: 60, height: 16),
                ],
              ),
            ),
            ShimmerBox(
              width: AppSpacing.menuRowPictureWidth,
              height: AppSpacing.menuRowMinHeight - 2 * AppSpacing.md,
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
