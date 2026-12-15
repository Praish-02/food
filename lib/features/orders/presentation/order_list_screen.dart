import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../application/order_providers.dart';
import '../data/order.dart';
import 'widgets/order_row.dart';

/// Profile → My Orders: all orders in one card, with a line between them.
/// Protected: guests are sent to login first.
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
    // Why the next page couldn't be loaded, if it couldn't.
    final moreError = orders.isLoading ? null : orders.error;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myOrders)),
      body: switch (orders) {
        // Also while more orders load, and when that fails.
        AsyncValue(hasValue: true, value: final page?) => RefreshIndicator(
            onRefresh: () => _refresh(context, ref),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (page.items.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: AppSpacing.paddingAllLg,
                      child: EmptyState(
                        title: AppStrings.noOrders,
                        subtitle: AppStrings.noOrdersSubtitle,
                        icon: Icons.receipt_long_outlined,
                        actionText: AppStrings.browseRestaurants,
                        onAction: () => context.go(AppRoutes.restaurants),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: AppSpacing.pagePadding,
                    sliver: DecoratedSliver(
                      decoration: ShadowCard.sliverDecoration(context),
                      // Orders are only built when they are (almost) visible.
                      sliver: SliverList.separated(
                        itemCount: page.items.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          indent: AppSpacing.md,
                          endIndent: AppSpacing.md,
                        ),
                        itemBuilder: (_, index) =>
                            _row(context, page.items, index),
                      ),
                    ),
                  ),
                // Also while more orders load, and when that fails.
                if (page.hasMore)
                  SliverToBoxAdapter(
                    child: LoadMoreRow(
                      error:
                          moreError is ApiException ? moreError.message : null,
                      onLoadMore: ref.read(ordersProvider.notifier).loadMore,
                    ),
                  ),
              ],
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

  Widget _row(BuildContext context, List<Order> orders, int index) {
    final order = orders[index];
    const corner = Radius.circular(AppSpacing.radiusLg);
    return ClipRRect(
      key: ValueKey(order.id),
      // The ripple of a tap stays inside the card's round corners.
      borderRadius: BorderRadius.vertical(
        top: index == 0 ? corner : Radius.zero,
        bottom: index == orders.length - 1 ? corner : Radius.zero,
      ),
      child: OrderRow(
        order: order,
        onTap: () => context.push(AppRoutes.order(order.id)),
      ),
    );
  }
}

/// Shown while the orders load for the first time: the shape of the card.
class _OrdersSkeleton extends StatelessWidget {
  const _OrdersSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: ListView(
        padding: AppSpacing.pagePadding,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                indent: AppSpacing.md,
                endIndent: AppSpacing.md,
              ),
            const Padding(
              padding: AppSpacing.paddingAllMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  ShimmerBox(width: 160, height: 16),
                  ShimmerBox(width: double.infinity, height: 12),
                  ShimmerBox(width: 120, height: 12),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
