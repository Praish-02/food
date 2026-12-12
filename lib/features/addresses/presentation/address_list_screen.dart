import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../application/address_controller.dart';
import '../data/address.dart';
import 'widgets/address_card.dart';

/// Profile → Saved Addresses. Protected: guests are sent to login first.
class AddressListScreen extends ConsumerStatefulWidget {
  const AddressListScreen({super.key});

  @override
  ConsumerState<AddressListScreen> createState() => _AddressListScreenState();
}

class _AddressListScreenState extends ConsumerState<AddressListScreen> {
  /// True while Django deletes an address or changes the default.
  bool _busy = false;

  Future<void> _refresh() async {
    try {
      ref.invalidate(addressesProvider);
      await ref.read(addressesProvider.future);
    } on ApiException {
      // The screen itself shows what went wrong.
    }
  }

  Future<void> _makeDefault(Address address) => _change(
        (addresses) => addresses.makeDefault(address),
        done: AppStrings.defaultChanged,
      );

  Future<void> _delete(Address address) async {
    final confirmed = await showAppDialog(
      context: context,
      title: AppStrings.deleteAddressTitle,
      message: '${address.house}, ${address.area}',
      confirmText: AppStrings.delete,
      cancelText: AppStrings.cancel,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed != true || !mounted) return;
    await _change(
      (addresses) => addresses.delete(address),
      done: AppStrings.addressDeleted,
    );
  }

  Future<void> _change(
    Future<void> Function(AddressController addresses) change, {
    required String done,
  }) async {
    setState(() => _busy = true);
    try {
      await change(ref.read(addressesProvider.notifier));
      if (mounted) context.showSuccessSnackBar(done);
    } on ApiException catch (e) {
      if (mounted) context.showSnackBar(e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final addresses = ref.watch(addressesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.savedAddresses)),
      body: switch (addresses) {
        // Also when there is an older list: an address that was just saved
        // could be missing in it.
        AsyncValue(hasError: true, isLoading: false, :final error) =>
          ErrorState.from(
            error,
            onRetry: () => ref.invalidate(addressesProvider),
          ),
        // During a refresh the old list stays visible.
        AsyncData(value: final list) => _buildList(
            list,
            isLoading: _busy || addresses.isLoading,
          ),
        _ => const _AddressSkeleton(),
      },
      bottomNavigationBar: addresses is AsyncData
          ? SafeArea(
              child: Padding(
                padding: AppSpacing.paddingAllLg,
                child: PrimaryButton(
                  text: AppStrings.addAddress,
                  icon: Icons.add_rounded,
                  onPressed: () => context.push(AppRoutes.addressForm),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildList(List<Address> list, {required bool isLoading}) {
    if (list.isEmpty) {
      return const EmptyState(
        title: AppStrings.noAddresses,
        subtitle: AppStrings.noAddressesSubtitle,
        icon: Icons.location_on_outlined,
      );
    }
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.paddingAllLg,
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
            itemBuilder: (_, index) {
              final address = list[index];
              // One change at a time.
              return AddressCard(
                key: ValueKey(address.id),
                address: address,
                onEdit: isLoading
                    ? null
                    : () => context.push(AppRoutes.editAddress(address.id!)),
                onDelete: isLoading ? null : () => _delete(address),
                onMakeDefault: isLoading ? null : () => _makeDefault(address),
              );
            },
          ),
        ),
        if (isLoading) const LinearProgressIndicator(),
      ],
    );
  }
}

/// Shown while the addresses load for the first time.
class _AddressSkeleton extends StatelessWidget {
  const _AddressSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: ShimmerList(
        count: 3,
        padding: AppSpacing.paddingAllLg,
        itemBuilder: (_, _) => const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.lg),
          child: ShimmerBox(
            width: double.infinity,
            height: AppSpacing.addressCardSkeletonHeight,
            borderRadius: AppSpacing.radiusLg,
          ),
        ),
      ),
    );
  }
}
