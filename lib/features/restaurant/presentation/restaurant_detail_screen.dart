import 'package:flutter/material.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';

/// PLACEHOLDER. Replaced by the real restaurant page in stage D.
class RestaurantDetailScreen extends StatelessWidget {
  const RestaurantDetailScreen({super.key, required this.restaurantId});

  final int restaurantId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        title: AppStrings.restaurantNextStep,
        subtitle: 'Restaurant $restaurantId',
        icon: Icons.storefront_outlined,
      ),
    );
  }
}
