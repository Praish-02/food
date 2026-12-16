import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';
import 'widgets/settings_rows.dart';

/// Profile → About: the app's name and version, and the open-source licences.
/// More rows (terms, privacy policy, contact) go in the card at the bottom.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider).valueOrNull ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.about)),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          ShadowCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxxl,
            ),
            child: Column(
              children: [
                const AppLogo(),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  AppStrings.appName,
                  style: AppTextStyles.headlineMedium(
                    color: context.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.appTagline,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium(
                    color: context.textSecondaryColor,
                  ),
                ),
                if (version.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppStrings.version(version),
                    style: AppTextStyles.labelMedium(
                      color: context.textSecondaryColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsCard(
            rows: [
              SettingsRow(
                icon: Icons.description_outlined,
                title: AppStrings.licences,
                subtitle: AppStrings.licencesSubtitle,
                // Flutter makes this page from the packages the app uses.
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: AppStrings.appName,
                  applicationVersion: version,
                  applicationIcon: const Padding(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    child: AppLogo(size: 56),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
