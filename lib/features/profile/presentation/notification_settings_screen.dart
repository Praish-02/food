import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../notifications/push_registration.dart';
import 'widgets/settings_rows.dart';

/// Settings → Notifications. Order updates always come; offers and festival
/// wishes can be switched off.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offersOn = ref.watch(offersEnabledProvider);
    final offers = ref.read(offersEnabledProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.notificationSettings)),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          SettingsCard(
            rows: [
              SettingsRow(
                icon: Icons.delivery_dining_outlined,
                title: AppStrings.orderUpdatesSetting,
                subtitle: AppStrings.orderUpdatesSettingSubtitle,
                // On, and it stays on: without them nobody knows where the
                // food is. A lock, because a greyed-out switch looks off.
                trailing: Icon(
                  Icons.lock_outline_rounded,
                  size: AppSpacing.iconMd,
                  color: context.textSecondaryColor,
                ),
              ),
              SettingsRow(
                icon: Icons.campaign_outlined,
                title: AppStrings.offersSetting,
                subtitle: AppStrings.offersSettingSubtitle,
                onTap: () => offers.choose(!offersOn),
                trailing: Switch(value: offersOn, onChanged: offers.choose),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
