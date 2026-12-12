import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../catalog/data/paged_result.dart';
import '../data/order.dart';
import '../data/order_repository.dart';

/// The user's orders, the newest first. Starts with page 1, and [loadMore]
/// adds the next ones. To load again: `ref.invalidate(ordersProvider)`.
class OrderListController
    extends AutoDisposeAsyncNotifier<PagedResult<Order>> {
  /// False after the user left the screen.
  bool _isActive = true;

  @override
  Future<PagedResult<Order>> build() {
    _isActive = true;
    ref.onDispose(() => _isActive = false);
    return ref.watch(orderRepositoryProvider).getOrders();
  }

  /// Safe to call often while scrolling: it does nothing when a page is
  /// already loading or when there are no more pages.
  Future<void> loadMore() async {
    final shown = state.valueOrNull;
    if (shown == null || state.isLoading || !shown.hasMore) return;

    // Riverpod keeps the orders that are already there during this.
    state = const AsyncLoading();
    AsyncValue<PagedResult<Order>> next;
    try {
      final result = await ref
          .read(orderRepositoryProvider)
          .getOrders(page: shown.page + 1);
      // After a new order the rows shift, and one can come twice.
      final ids = {for (final order in shown.items) order.id};
      next = AsyncData(
        PagedResult(
          items: [
            ...shown.items,
            ...result.items.where((order) => !ids.contains(order.id)),
          ],
          page: result.page,
          count: result.count,
          hasMore: result.hasMore,
        ),
      );
    } on ApiException catch (e, stackTrace) {
      next = AsyncError(e, stackTrace);
    }
    // Not when the screen was closed or the list was loaded again meanwhile.
    if (_isActive && identical(state.valueOrNull, shown)) state = next;
  }

  /// Puts the newest version of one order in the list.
  void replace(Order order) {
    final shown = state.valueOrNull;
    if (shown == null) return;
    state = AsyncData(
      PagedResult(
        items: [
          for (final old in shown.items) old.id == order.id ? order : old,
        ],
        page: shown.page,
        count: shown.count,
        hasMore: shown.hasMore,
      ),
    );
  }
}

final ordersProvider = AsyncNotifierProvider.autoDispose<OrderListController,
    PagedResult<Order>>(OrderListController.new);

/// One order. Looks for a new status every 30 seconds, until the order is
/// delivered or cancelled. Stops when no screen shows it.
final orderProvider =
    FutureProvider.autoDispose.family<Order, int>((ref, id) async {
  final timer = Timer(const Duration(seconds: 30), ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  final order = await ref.watch(orderRepositoryProvider).getOrder(id);
  if (!order.isOpen) timer.cancel();
  return order;
});
