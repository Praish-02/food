import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../notifications/data/offer.dart';

/// An offer in the "Offers for you" row on Home: a rose tag icon, the title,
/// two lines of text and when it was sent.
class OfferTile extends StatelessWidget {
  const OfferTile({super.key, required this.offer, required this.onTap});

  final Offer offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.offerTileWidth,
      child: PressableCard(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.paddingAllMd,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Container(
                width: AppSpacing.listIconBox,
                height: AppSpacing.listIconBox,
                decoration: BoxDecoration(
                  color: context.tintColor,
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: Icon(
                  Icons.local_offer_rounded,
                  size: AppSpacing.iconMd,
                  color: context.accentTextColor,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Text(
                      offer.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium(
                        color: context.textPrimaryColor,
                      ),
                    ),
                    Text(
                      offer.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(
                        color: context.textSecondaryColor,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatSentAt(offer.sentAt),
                      style: AppTextStyles.labelSmall(
                        color: context.accentTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
