import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/data/app_user.dart';
import 'widgets/light_dark_switch.dart';
import 'widgets/settings_rows.dart';

/// The logged-in user's profile. Protected: guests are sent to login first.
///
/// Who they are in a card at the top, with the light/dark switch, then cards
/// of rows with a line between them: their orders and addresses, More
/// (account, settings, feedback, about), and Logout. Little room around the
/// cards, so that they are almost as wide as the screen.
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

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profile)),
      body: user == null
          // The app started offline and couldn't load the profile yet.
          ? ErrorState.generic(
              message: AppStrings.profileNotLoaded,
              onRetry: () =>
                  ref.read(authControllerProvider.notifier).refreshUser(),
            )
          : ListView(
              padding: AppSpacing.pagePadding,
              children: [
                _UserCard(user: user),
                const SizedBox(height: AppSpacing.lg),
                const SettingsSectionLabel(AppStrings.activitySection),
                SettingsCard(
                  rows: [
                    SettingsRow(
                      icon: Icons.receipt_long_outlined,
                      title: AppStrings.myOrders,
                      subtitle: AppStrings.myOrdersSubtitle,
                      onTap: () => context.push(AppRoutes.orders),
                    ),
                    SettingsRow(
                      icon: Icons.location_on_outlined,
                      title: AppStrings.savedAddresses,
                      subtitle: AppStrings.savedAddressesSubtitle,
                      onTap: () => context.push(AppRoutes.addresses),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const SettingsSectionLabel(AppStrings.moreSection),
                SettingsCard(
                  rows: [
                    SettingsRow(
                      icon: Icons.person_outline_rounded,
                      title: AppStrings.account,
                      subtitle: AppStrings.accountSubtitle,
                      onTap: () => context.push(AppRoutes.account),
                    ),
                    SettingsRow(
                      icon: Icons.settings_outlined,
                      title: AppStrings.settings,
                      subtitle: AppStrings.settingsSubtitle,
                      onTap: () => context.push(AppRoutes.settings),
                    ),
                    SettingsRow(
                      icon: Icons.rate_review_outlined,
                      title: AppStrings.sendFeedback,
                      subtitle: AppStrings.sendFeedbackSubtitle,
                      onTap: () => context.push(AppRoutes.feedback),
                    ),
                    SettingsRow(
                      icon: Icons.info_outline_rounded,
                      title: AppStrings.about,
                      subtitle: AppStrings.aboutSubtitle,
                      onTap: () => context.push(AppRoutes.about),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SettingsCard(
                  rows: [
                    SettingsRow(
                      icon: Icons.logout_rounded,
                      title: AppStrings.logout,
                      color: context.dangerColor,
                      arrow: false, // asks first, opens no page
                      onTap: () => _confirmLogout(context, ref),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// The user's first letter, name and phone number on a warm glow, a link to
/// change them, and the light/dark switch at the right.
class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return ShadowCard(
      radius: AppSpacing.radiusXl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [context.tintColor, context.cardColor],
          ),
        ),
        child: Padding(
          padding: AppSpacing.paddingAllLg,
          child: Row(
            spacing: AppSpacing.lg,
            children: [
              UserAvatar(name: user.name, size: AppSpacing.avatarLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Text(
                      user.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineSmall(
                        color: context.textPrimaryColor,
                      ),
                    ),
                    Text(
                      formatPhone(user.phone),
                      style: AppTextStyles.bodyMedium(
                        color: context.textSecondaryColor,
                      ),
                    ),
                    const _EditProfileLink(),
                  ],
                ),
              ),
              const LightDarkSwitch(),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Edit Profile ▸" in the accent colour, below the phone number.
class _EditProfileLink extends StatelessWidget {
  const _EditProfileLink();

  @override
  Widget build(BuildContext context) {
    final color = context.accentTextColor;

    return InkWell(
      onTap: () => context.push(AppRoutes.editProfile),
      borderRadius: AppSpacing.borderRadiusSm,
      child: Padding(
        // A bigger place to tap, without moving the text much.
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Flexible: on two lines when there is little room.
            Flexible(
              child: Text(
                AppStrings.editProfile,
                style: AppTextStyles.labelLarge(color: color),
              ),
            ),
            Icon(
              Icons.arrow_right_rounded,
              size: AppSpacing.iconMd,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}

/// The user's first letter in a warm circle. A person when there is no name.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final letter = name.trim().characters.firstOrNull?.toUpperCase();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        shape: BoxShape.circle,
        boxShadow: AppShadows.onPicture,
      ),
      child: letter == null
          ? Icon(Icons.person_rounded, size: size / 2, color: AppColors.white)
          : Text(
              letter,
              // 20 in the 64 big circle on the profile, and as much bigger
              // in a bigger one.
              style: AppTextStyles.headlineMedium(color: AppColors.white)
                  .copyWith(fontSize: size * 20 / 64),
            ),
    );
  }
}
