import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/core.dart';
import '../../../catalog/application/catalog_providers.dart';
import '../../../catalog/data/restaurant_query.dart';
import 'sort_sheet.dart';

/// The row with Sort, the active category, "Open now" and "Pure veg".
/// It only shows [query]; every tap is passed on through [onChanged].
class RestaurantFilterBar extends ConsumerWidget {
  const RestaurantFilterBar({
    super.key,
    required this.query,
    required this.onChanged,
  });

  final RestaurantQuery query;
  final ValueChanged<RestaurantQuery> onChanged;

  Future<void> _pickOrdering(BuildContext context) async {
    final ordering = await showSortSheet(context, selected: query.ordering);
    if (ordering != null) onChanged(query.copyWith(ordering: ordering));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppSpacing.paddingHorizontalLg,
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          ActionChip(
            avatar: const Icon(Icons.swap_vert_rounded),
            label: Text(
              query.ordering == RestaurantOrdering.standard
                  ? AppStrings.sort
                  : orderingLabel(query.ordering),
            ),
            onPressed: () => _pickOrdering(context),
          ),
          if (query.categorySlug.isNotEmpty)
            InputChip(
              selected: true,
              showCheckmark: false,
              label: Text(_categoryName(ref)),
              onDeleted: () => onChanged(query.copyWith(categorySlug: '')),
            ),
          if (query.isFeatured)
            InputChip(
              selected: true,
              showCheckmark: false,
              label: const Text(AppStrings.recommended),
              onDeleted: () => onChanged(query.copyWith(isFeatured: false)),
            ),
          FilterChip(
            label: const Text(AppStrings.openNow),
            selected: query.isOpen,
            onSelected: (on) => onChanged(query.copyWith(isOpen: on)),
          ),
          FilterChip(
            label: const Text(AppStrings.pureVeg),
            selected: query.isPureVeg,
            onSelected: (on) => onChanged(query.copyWith(isPureVeg: on)),
          ),
        ],
      ),
    );
  }

  /// The address only has the slug ("street-food"). Shows that until the
  /// name ("Street Food") is loaded.
  String _categoryName(WidgetRef ref) {
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    for (final category in categories) {
      if (category.slug == query.categorySlug) return category.name;
    }
    return query.categorySlug;
  }
}
