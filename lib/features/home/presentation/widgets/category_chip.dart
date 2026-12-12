import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/category.dart';

/// A category's name with its small round picture.
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      avatar: AppCachedImage(
        imageUrl: category.image,
        width: AppSpacing.iconLg,
        height: AppSpacing.iconLg,
        borderRadius: AppSpacing.radiusRound,
        iconSize: AppSpacing.iconSm,
        placeholderIcon: Icons.fastfood_outlined,
      ),
      label: Text(category.name),
    );
  }
}
