import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../application/offers_providers.dart';
import '../data/offer.dart';

/// The bell on Home: the latest offers, festival wishes and news for all
/// customers, newest first. Open to guests too.
class OffersScreen extends ConsumerStatefulWidget {
  const OffersScreen({super.key});

  @override
  ConsumerState<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends ConsumerState<OffersScreen> {
  /// What was seen before this page opened: newer offers get a "New" label.
  late final DateTime? _seenBefore;

  @override
  void initState() {
    super.initState();
    _seenBefore = ref.read(offersSeenProvider);
    // Seeing the list takes the red dot off the bell.
    ref.listenManual(
      offersProvider,
      (_, offers) => _markSeen(offers.valueOrNull),
      fireImmediately: true,
    );
  }

  void _markSeen(List<Offer>? offers) {
    final newest = offers?.firstOrNull;
    if (newest == null) return;
    // After the frame: a provider may not change while widgets are built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(offersSeenProvider.notifier).seen(newest.sentAt);
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(offersProvider);
    try {
      await ref.read(offersProvider.future);
    } on ApiException catch (e) {
      // The old list stays on the screen, so only show a short message.
      if (mounted && ref.read(offersProvider).hasValue) {
        context.showSnackBar(e.message, isError: true);
      }
    }
  }

  bool _isNew(Offer offer) {
    final seen = _seenBefore;
    return seen == null || offer.sentAt.isAfter(seen);
  }

  @override
  Widget build(BuildContext context) {
    final offers = ref.watch(offersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.offersAndNews)),
      body: switch (offers) {
        // Also during a refresh: the old list stays.
        AsyncValue(hasValue: true, value: final offers?) => RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              // Scrollable even when empty, so that pull to refresh works.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.pagePadding,
              children: [
                if (offers.isEmpty)
                  const EmptyState(
                    title: AppStrings.noOffers,
                    subtitle: AppStrings.noOffersSubtitle,
                    icon: Icons.notifications_none_rounded,
                  ),
                for (final offer in offers)
                  Padding(
                    key: ValueKey(offer.id),
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _OfferCard(
                      offer: offer,
                      isNew: _isNew(offer),
                      onTap: switch (offer.restaurantId) {
                        final int id => () =>
                            context.push(AppRoutes.restaurant(id)),
                        null => null,
                      },
                    ),
                  ),
              ],
            ),
          ),
        AsyncValue(hasError: true, isLoading: false, :final error) =>
          ErrorState.from(
            error,
            onRetry: () => ref.invalidate(offersProvider),
          ),
        _ => const _OffersSkeleton(),
      },
    );
  }
}

/// One offer: its picture (if any), title, text and when it was sent.
class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer, required this.isNew, this.onTap});

  final Offer offer;
  final bool isNew;

  /// Null = the offer has no restaurant, so there is nothing to open.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressableCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (offer.image != null)
            AspectRatio(
              aspectRatio: 2,
              child: AppCachedImage(
                imageUrl: offer.image,
                width: double.infinity,
                placeholderIcon: Icons.local_offer_outlined,
              ),
            ),
          Padding(
            padding: AppSpacing.paddingAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  offer.title,
                  style: AppTextStyles.titleMedium(
                    color: context.textPrimaryColor,
                  ),
                ),
                Text(
                  offer.body,
                  style: AppTextStyles.bodyMedium(
                    color: context.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    if (isNew)
                      AppTag(
                        label: AppStrings.newOffer,
                        color: context.accentColor,
                        textColor: context.onAccentColor,
                      ),
                    Expanded(
                      child: Text(
                        formatSentAt(offer.sentAt),
                        style: AppTextStyles.labelMedium(
                          color: context.textSecondaryColor,
                        ),
                      ),
                    ),
                    if (onTap != null)
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: AppSpacing.iconMd,
                        color: context.accentTextColor,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown while the offers load for the first time.
class _OffersSkeleton extends StatelessWidget {
  const _OffersSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: [
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: ShimmerBox(
                width: double.infinity,
                height: AppSpacing.offerSkeletonHeight,
                borderRadius: AppSpacing.radiusLg,
              ),
            ),
        ],
      ),
    );
  }
}
