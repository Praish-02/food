import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../auth/application/auth_controller.dart';

/// The logged-in user's profile. Protected: guests are sent to login first.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppDialog(
      context: context,
      title: AppStrings.logoutConfirmTitle,
      message: AppStrings.logoutConfirmMessage,
      confirmText: AppStrings.logout,
      cancelText: AppStrings.cancel,
      icon: Icons.logout_rounded,
    );
    // Logged out: the router sends the user to the login screen.
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;

    // Opened right after a login there is no screen underneath:
    // back then goes home instead of closing the app.
    final canPop = context.canPop();
    void goHome() => context.go(AppRoutes.home);

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goHome();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.profile),
          leading: canPop ? null : BackButton(onPressed: goHome),
        ),
        body: user == null
            // The app started offline and couldn't load the profile yet.
            ? ErrorState.generic(
                message: AppStrings.profileNotLoaded,
                onRetry: () =>
                    ref.read(authControllerProvider.notifier).refreshUser(),
              )
            : ListView(
                padding: AppSpacing.paddingAllXxl,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.primarySurface,
                      child: Text(
                        user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                        style: AppTextStyles.headlineMedium(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    user.name,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineSmall(),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    user.phone,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyLarge(
                      color: context.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: Text(user.email ?? AppStrings.noEmail),
                  ),
                  ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: Text('Role: ${user.role}'),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  SecondaryButton(
                    text: AppStrings.logout,
                    icon: Icons.logout_rounded,
                    color: AppColors.error,
                    onPressed: () => _confirmLogout(context, ref),
                  ),
                ],
              ),
      ),
    );
  }
}
