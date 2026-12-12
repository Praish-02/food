import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';

/// Grey shapes in the place of the restaurant while it loads.
class RestaurantDetailSkeleton extends StatelessWidget {
  const RestaurantDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        ShimmerLoader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // As high as the real picture, so nothing jumps.
              ShimmerBox(
                width: double.infinity,
                height: AppSpacing.bannerHeight + context.viewPadding.top,
                borderRadius: 0,
              ),
              const Padding(
                padding: AppSpacing.paddingAllLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.md,
                  children: [
                    ShimmerBox(
                      width: AppSpacing.compactCardWidth,
                      height: AppSpacing.xxl,
                    ),
                    ShimmerBox(
                      width: AppSpacing.dishCardWidth,
                      height: AppSpacing.lg,
                    ),
                    ShimmerBox(
                      width: AppSpacing.dishCardWidth,
                      height: AppSpacing.lg,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (var i = 0; i < 4; i++) const ShimmerMenuItemTile(),
      ],
    );
  }
}
