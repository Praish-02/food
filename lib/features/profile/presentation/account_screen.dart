import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import 'widgets/settings_rows.dart';

/// Profile → Account: change the profile, or delete the account.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.account)),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          SettingsCard(
            rows: [
              SettingsRow(
                icon: Icons.edit_outlined,
                title: AppStrings.editProfile,
                onTap: () => context.push(AppRoutes.editProfile),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsCard(
            rows: [
              SettingsRow(
                icon: Icons.delete_outline_rounded,
                title: AppStrings.deleteAccount,
                color: context.dangerColor,
                onTap: () => context.push(AppRoutes.deleteAccount),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
