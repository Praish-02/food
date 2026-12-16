import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import 'widgets/settings_rows.dart';

/// Profile → Settings. Only notifications for now: more rows go in the same
/// card.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          SettingsCard(
            rows: [
              SettingsRow(
                icon: Icons.notifications_none_rounded,
                title: AppStrings.notificationSettings,
                subtitle: AppStrings.notificationSettingsSubtitle,
                onTap: () => context.push(AppRoutes.notificationSettings),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
