import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/restaurant_query.dart';

/// The text for a sort order.
String orderingLabel(RestaurantOrdering ordering) => switch (ordering) {
      RestaurantOrdering.standard => AppStrings.sortStandard,
      RestaurantOrdering.rating => AppStrings.sortRating,
      RestaurantOrdering.deliveryTime => AppStrings.sortDeliveryTime,
      RestaurantOrdering.deliveryFee => AppStrings.sortDeliveryFee,
      RestaurantOrdering.name => AppStrings.sortName,
    };

/// Lets the user pick a sort order. Null when the sheet is closed without
/// choosing anything.
Future<RestaurantOrdering?> showSortSheet(
  BuildContext context, {
  required RestaurantOrdering selected,
}) {
  return showAppBottomSheet<RestaurantOrdering>(
    context: context,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: AppStrings.sortBy),
            const SizedBox(height: AppSpacing.sm),
            for (final ordering in RestaurantOrdering.values)
              ListTile(
                title: Text(orderingLabel(ordering)),
                selected: ordering == selected,
                selectedColor: context.accentTextColor,
                trailing: ordering == selected
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(context, ordering),
              ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    ),
  );
}
