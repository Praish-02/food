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
              // As high as the real picture and as round at the bottom, so
              // nothing jumps.
              ClipRRect(
                borderRadius: AppSpacing.headerBorderRadius,
                child: ShimmerBox(
                  width: double.infinity,
                  height: AppSpacing.bannerHeight + context.viewPadding.top,
                  borderRadius: 0,
                ),
              ),
              // The restaurant's card.
              const Padding(
                padding: AppSpacing.pagePadding,
                child: ShimmerBox(
                  width: double.infinity,
                  height: AppSpacing.restaurantInfoSkeletonHeight,
                  borderRadius: AppSpacing.radiusXl,
                ),
              ),
            ],
          ),
        ),
        // In the shape of the menu: dishes with a line between them.
        for (var i = 0; i < 3; i++) ...[
          if (i > 0)
            const Divider(
              height: 1,
              indent: AppSpacing.lg,
              endIndent: AppSpacing.lg,
            ),
          const ShimmerMenuItemRow(),
        ],
      ],
    );
  }
}
