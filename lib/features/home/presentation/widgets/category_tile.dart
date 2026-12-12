import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/category.dart';

/// Round picture with the category's name below it.
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppSpacing.borderRadiusMd,
      child: SizedBox(
        width: AppSpacing.avatarXl,
        child: Column(
          children: [
            AppCachedImage(
              imageUrl: category.image,
              width: AppSpacing.avatarLg,
              height: AppSpacing.avatarLg,
              borderRadius: AppSpacing.radiusRound,
              placeholderIcon: Icons.fastfood_outlined,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelMedium(color: context.textPrimaryColor),
            ),
          ],
        ),
      ),
    );
  }
}
