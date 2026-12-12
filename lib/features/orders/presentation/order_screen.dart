import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../addresses/presentation/widgets/address_details.dart';
import '../application/order_providers.dart';
import '../data/order.dart';
import '../data/order_repository.dart';
import 'widgets/cash_on_delivery.dart';
import 'widgets/order_progress.dart';
import 'widgets/ordered_dish.dart';

/// One order and how far it is. Opens right after ordering, and from My Orders.
/// Protected: guests are sent to login first.
class OrderScreen extends ConsumerStatefulWidget {
  const OrderScreen({super.key, required this.orderId, this.justPlaced = false});

  final int orderId;

  /// Also says that the order went through.
  final bool justPlaced;

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  bool _isCancelling = false;

  late final _provider = orderProvider(widget.orderId);

  Future<void> _refresh() async {
    ref.invalidate(_provider);
    try {
      await ref.read(_provider.future);
    } on ApiException catch (e) {
      // The old status stays on the screen, so only show a short message.
      // Without one, the screen itself shows what went wrong.
      if (mounted && ref.read(_provider).hasValue) {
        context.showSnackBar(e.message, isError: true);
      }
    }
  }

  Future<void> _cancel() async {
    final confirmed = await showAppDialog(
      context: context,
      title: AppStrings.cancelOrderTitle,
      message: AppStrings.cancelOrderMessage,
      confirmText: AppStrings.cancelOrder,
      cancelText: AppStrings.keepOrder,
      icon: Icons.cancel_outlined,
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isCancelling = true);
    try {
      await ref.read(orderRepositoryProvider).cancel(widget.orderId);
      if (mounted) context.showSuccessSnackBar(AppStrings.orderCancelled);
    } on ApiException catch (e) {
      if (mounted) context.showSnackBar(e.message, isError: true);
    }
    // Also after an error: maybe the restaurant just accepted the order.
    if (mounted) await _refresh();
    if (mounted) setState(() => _isCancelling = false);
  }

  @override
  Widget build(BuildContext context) {
    final order = ref.watch(_provider);

    // My Orders, below this screen, shows the new status too.
    ref.listen(_provider, (_, next) {
      if (next case AsyncData(:final value) when ref.exists(ordersProvider)) {
        ref.read(ordersProvider.notifier).replace(value);
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text('${AppStrings.order} #${widget.orderId}')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppSpacing.paddingAllLg,
          children: [
            if (widget.justPlaced) ...[
              const _OrderPlaced(),
              const SizedBox(height: AppSpacing.lg),
            ],
            ...switch (order) {
              // During a refresh, and when that fails, the order stays visible.
              AsyncValue(hasValue: true, value: final order?) =>
                _buildOrder(order),
              AsyncValue(hasError: true, isLoading: false, :final error) => [
                  ErrorState.from(
                    error,
                    onRetry: () => ref.invalidate(_provider),
                  ),
                ],
              _ => const [_OrderSkeleton()],
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _buildOrder(Order order) {
    final restaurantId = order.restaurantId;

    return [
      TitledCard(
        title: formatDateTime(order.createdAt),
        children: [
          OrderProgress(order.status, cancelReason: order.cancelReason),
          if (order.canCancel) ...[
            const SizedBox(height: AppSpacing.xs),
            SecondaryButton(
              text: AppStrings.cancelOrder,
              isLoading: _isCancelling,
              onPressed: _cancel,
            ),
          ],
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      TitledCard(
        title: order.restaurantName,
        actionText: AppStrings.menu,
        onAction: restaurantId == null
            ? null
            : () => context.push(AppRoutes.restaurant(restaurantId)),
        children: [
          for (final item in order.items)
            OrderedDish(
              name: item.name,
              isVeg: item.isVeg,
              quantity: item.quantity,
              total: item.total,
            ),
          const Divider(),
          BillRow(
            label: AppStrings.itemTotal,
            value: formatPrice(order.itemTotal),
          ),
          BillRow.deliveryFee(order.deliveryFee),
          BillRow(
            label: AppStrings.grandTotal,
            value: formatPrice(order.total),
            isTotal: true,
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      TitledCard(
        title: AppStrings.deliveryAddress,
        children: [
          AddressDetails(
            label: order.addressLabel,
            address: order.address,
            contactName: order.contactName,
            contactPhone: order.contactPhone,
          ),
        ],
      ),
      if (order.isOpen) ...const [
        SizedBox(height: AppSpacing.lg),
        CashOnDelivery(),
      ],
    ];
  }
}

/// The good news, right after ordering.
class _OrderPlaced extends StatelessWidget {
  const _OrderPlaced();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: context.tintColor,
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Icon(
              Icons.celebration_outlined,
              size: AppSpacing.iconHuge,
              color: context.accentTextColor,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    AppStrings.orderPlaced,
                    style: AppTextStyles.headlineSmall(
                      color: context.textPrimaryColor,
                    ),
                  ),
                  Text(
                    AppStrings.orderPlacedInfo,
                    style: AppTextStyles.bodyMedium(
                      color: context.textPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown while the order loads for the first time.
class _OrderSkeleton extends StatelessWidget {
  const _OrderSkeleton();

  @override
  Widget build(BuildContext context) {
    const box = ShimmerBox(
      width: double.infinity,
      height: AppSpacing.orderSkeletonHeight,
      borderRadius: AppSpacing.radiusLg,
    );
    return const ShimmerLoader(
      child: Column(spacing: AppSpacing.lg, children: [box, box]),
    );
  }
}
