import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../application/order_providers.dart';
import 'widgets/order_card.dart';

/// Profile → My Orders. Protected: guests are sent to login first.
class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    ref.invalidate(ordersProvider);
    try {
      await ref.read(ordersProvider.future);
    } on ApiException catch (e) {
      // The old list stays on the screen, so only show a short message.
      if (context.mounted && ref.read(ordersProvider).hasValue) {
        context.showSnackBar(e.message, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myOrders)),
      body: switch (orders) {
        // Also while more orders load, and when that fails.
        AsyncValue(hasValue: true, value: final page?) => RefreshIndicator(
            onRefresh: () => _refresh(context, ref),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.paddingAllLg,
              // One extra row: the empty state, or the loader at the end.
              itemCount: page.items.length +
                  (page.items.isEmpty || page.hasMore ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
              itemBuilder: (_, index) {
                if (page.items.isEmpty) {
                  return EmptyState(
                    title: AppStrings.noOrders,
                    subtitle: AppStrings.noOrdersSubtitle,
                    icon: Icons.receipt_long_outlined,
                    actionText: AppStrings.browseRestaurants,
                    onAction: () => context.go(AppRoutes.restaurants),
                  );
                }
                if (index == page.items.length) {
                  final error = orders.isLoading ? null : orders.error;
                  return LoadMoreRow(
                    error: error is ApiException ? error.message : null,
                    onLoadMore: ref.read(ordersProvider.notifier).loadMore,
                  );
                }
                final order = page.items[index];
                return OrderCard(
                  key: ValueKey(order.id),
                  order: order,
                  onTap: () => context.push(AppRoutes.order(order.id)),
                );
              },
            ),
          ),
        AsyncValue(hasError: true, isLoading: false, :final error) =>
          ErrorState.from(
            error,
            onRetry: () => ref.invalidate(ordersProvider),
          ),
        _ => const _OrdersSkeleton(),
      },
    );
  }
}

/// Shown while the orders load for the first time.
class _OrdersSkeleton extends StatelessWidget {
  const _OrdersSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: ShimmerList(
        count: 4,
        padding: AppSpacing.paddingAllLg,
        itemBuilder: (_, _) => const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.lg),
          child: ShimmerBox(
            width: double.infinity,
            height: AppSpacing.orderCardSkeletonHeight,
            borderRadius: AppSpacing.radiusLg,
          ),
        ),
      ),
    );
  }
}
