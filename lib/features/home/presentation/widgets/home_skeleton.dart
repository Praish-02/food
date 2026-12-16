import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import 'horizontal_row.dart';

/// Grey shapes in the place of the home content while it loads.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lg,
        children: [
          _row(
            count: 5,
            width: AppSpacing.categoryTileSize,
            height: AppSpacing.categoryTileSize,
          ),
          _title,
          _row(
            count: 3,
            width: AppSpacing.dishCardWidth,
            height: AppSpacing.dishCardSkeletonHeight,
          ),
          _title,
          _wide(height: AppSpacing.thumbnailLg),
        ],
      ),
    );
  }

  static const _title = Padding(
    padding: AppSpacing.paddingHorizontalLg,
    child: ShimmerBox(width: AppSpacing.dishCardWidth, height: AppSpacing.xl),
  );

  Widget _wide({required double height}) => Padding(
        padding: AppSpacing.cardMarginHorizontal,
        child: ShimmerBox(
          width: double.infinity,
          height: height,
          borderRadius: AppSpacing.radiusLg,
        ),
      );

  Widget _row({
    required int count,
    required double width,
    required double height,
  }) =>
      HorizontalRow(
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < count; i++)
            ShimmerBox(
              width: width,
              height: height,
              borderRadius: AppSpacing.radiusLg,
            ),
        ],
      );
}
