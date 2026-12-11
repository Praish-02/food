import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../auth/application/auth_controller.dart';

/// PLACEHOLDER home. Open to guests and logged-in users.
/// Replaced by the real restaurant list once the catalog API exists.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final greeting = auth.isLoggedIn && (user?.name.isNotEmpty ?? false)
        ? 'Hi ${user!.name} 👋'
        : 'Hi there 👋';

    return Scaffold(
      appBar: AppBar(
        title: Text(AppConfig.appName),
        actions: [
          // For a guest this goes to login first, then back to the profile.
          AppIconButton(
            icon: Icons.person_outline_rounded,
            tooltip: AppStrings.profile,
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.paddingAllLg,
        children: [
          Text(greeting, style: AppTextStyles.headlineMedium()),
          const SizedBox(height: AppSpacing.xs),
          Text(
            auth.isLoggedIn
                ? 'Logged in as ${user?.phone ?? ''}'
                : AppStrings.browsingAsGuest,
            style: AppTextStyles.bodyMedium(color: context.textSecondaryColor),
          ),
          const SizedBox(height: AppSpacing.xxl),
          const EmptyState(
            title: AppStrings.restaurantsComingSoon,
            subtitle: AppStrings.restaurantsComingSoonSubtitle,
            icon: Icons.restaurant_menu_rounded,
            compact: true,
          ),
          if (!auth.isLoggedIn) ...[
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              text: AppStrings.login,
              onPressed: () => context.push(AppRoutes.login),
            ),
          ],
          if (kDebugMode) ...[
            const SizedBox(height: AppSpacing.huge),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Text('Developer (debug builds only)',
                style: AppTextStyles.labelLarge(
                  color: context.textSecondaryColor,
                )),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              text: 'Theme preview',
              icon: Icons.palette_outlined,
              onPressed: () => context.push(AppRoutes.devTheme),
            ),
          ],
        ],
      ),
    );
  }
}
