import 'package:flutter/material.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';

/// PLACEHOLDER. TODO(step4): replaced by the real cart.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.cart)),
      body: const EmptyState(
        title: AppStrings.cartComingSoon,
        subtitle: AppStrings.cartComingSoonSubtitle,
        icon: Icons.shopping_cart_outlined,
      ),
    );
  }
}
