import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/category.dart';

/// A category on Home: its picture in a rounded square, the name below.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required Category this.category,
    required this.onTap,
  });

  /// The first tile, with an icon: all restaurants.
  const CategoryTile.all({super.key, required this.onTap}) : category = null;

  /// Null = the "All" tile.
  final Category? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final category = this.category;

    return SizedBox(
      width: AppSpacing.categoryTileWidth,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.borderRadiusLg,
          child: Column(
            spacing: AppSpacing.sm,
            children: [
              Container(
                width: AppSpacing.categoryTileSize,
                height: AppSpacing.categoryTileSize,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: category == null
                      ? context.tintColor
                      : context.cardColor,
                  borderRadius: AppSpacing.borderRadiusLg,
                  boxShadow: context.cardShadow,
                ),
                child: category == null
                    ? Icon(
                        Icons.restaurant_menu_rounded,
                        size: AppSpacing.iconXl,
                        color: context.accentTextColor,
                      )
                    : AppCachedImage(
                        imageUrl: category.image,
                        width: AppSpacing.categoryTileSize,
                        height: AppSpacing.categoryTileSize,
                        iconSize: AppSpacing.iconLg,
                        placeholderIcon: Icons.fastfood_outlined,
                      ),
              ),
              Text(
                category?.name ?? AppStrings.all,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.labelMedium(
                  color: context.textPrimaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
