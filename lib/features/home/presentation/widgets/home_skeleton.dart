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
        children: [
          _row(
            count: 6,
            width: AppSpacing.avatarLg,
            height: AppSpacing.avatarLg,
            radius: AppSpacing.radiusRound,
          ),
          _title,
          _row(
            count: 3,
            width: AppSpacing.compactCardWidth,
            height: AppSpacing.bannerHeight,
            radius: AppSpacing.radiusMd,
          ),
          _title,
          _row(
            count: 4,
            width: AppSpacing.dishCardWidth,
            height: AppSpacing.bannerHeight,
            radius: AppSpacing.radiusMd,
          ),
        ],
      ),
    );
  }

  static const _title = Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.xxl,
      AppSpacing.lg,
      AppSpacing.md,
    ),
    child: ShimmerBox(width: AppSpacing.dishCardWidth, height: AppSpacing.xl),
  );

  Widget _row({
    required int count,
    required double width,
    required double height,
    required double radius,
  }) =>
      HorizontalRow(
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < count; i++)
            ShimmerBox(width: width, height: height, borderRadius: radius),
        ],
      );
}
