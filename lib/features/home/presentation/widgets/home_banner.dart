import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';

/// The big picture at the top of Home.
class HomeBanner extends StatelessWidget {
  const HomeBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.cardMarginHorizontal,
      child: PressableCard(
        onTap: onTap,
        color: context.headerColor,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
          side: BorderSide(color: context.accentColor),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: AppSpacing.bannerPictureWidth,
              child: SvgPicture.asset(
                'assets/images/banner_food.svg',
                fit: BoxFit.cover,
                alignment: Alignment.centerLeft,
                excludeFromSemantics: true,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.bannerPictureWidth,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  Text(
                    AppStrings.bannerSmall,
                    style: AppTextStyles.labelSmall(color: AppColors.highlight),
                  ),
                  Text(
                    AppStrings.bannerTitle,
                    style: AppTextStyles.headlineMedium(
                      color: AppColors.onHeader,
                    ),
                  ),
                  const _OrderNow(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Only looks like a button: the whole banner can be tapped.
class _OrderNow extends StatelessWidget {
  const _OrderNow();

  @override
  Widget build(BuildContext context) {
    final color = context.onAccentColor;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.accentColor,
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Flexible(
            child: Text(
              AppStrings.orderNow,
              style: AppTextStyles.labelLarge(color: color),
            ),
          ),
          Icon(
            Icons.arrow_forward_rounded,
            size: AppSpacing.iconSm,
            color: color,
          ),
        ],
      ),
    );
  }
}
