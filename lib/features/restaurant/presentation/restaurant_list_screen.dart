import 'package:flutter/material.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';

/// PLACEHOLDER for the Search tab: shows which filters it was opened with.
/// Replaced by the real list in stage C.
class RestaurantListScreen extends StatelessWidget {
  const RestaurantListScreen({
    super.key,
    this.categorySlug = '',
    this.search = '',
    this.isFeatured = false,
  });

  final String categorySlug;
  final String search;
  final bool isFeatured;

  @override
  Widget build(BuildContext context) {
    final filters = [
      if (categorySlug.isNotEmpty) 'category: $categorySlug',
      if (search.isNotEmpty) 'search: $search',
      if (isFeatured) 'featured',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.search)),
      body: EmptyState(
        title: AppStrings.restaurantsNextStep,
        subtitle: filters.isEmpty ? null : filters.join(', '),
        icon: Icons.search_rounded,
      ),
    );
  }
}
