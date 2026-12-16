import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/data/app_user.dart';
import '../../notifications/push_registration.dart';

/// The logged-in user's profile. Protected: guests are sent to login first.
///
/// Who they are in a card at the top, then cards of rows with a line between
/// them: their details, their orders and addresses, and Logout. Little room
/// around the cards, so that they are almost as wide as the screen.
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
    final offersOn = ref.watch(offersEnabledProvider);
    final offers = ref.read(offersEnabledProvider.notifier);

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
                const _SectionLabel(AppStrings.accountSection),
                _RowsCard(
                  rows: [
                    _Row(
                      icon: Icons.email_outlined,
                      title: AppStrings.email,
                      subtitle: user.email ?? AppStrings.noEmail,
                    ),
                    _Row(
                      icon: Icons.badge_outlined,
                      title: AppStrings.role,
                      subtitle: _capitalized(user.role),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const _SectionLabel(AppStrings.activitySection),
                _RowsCard(
                  rows: [
                    _Row(
                      icon: Icons.receipt_long_outlined,
                      title: AppStrings.myOrders,
                      subtitle: AppStrings.myOrdersSubtitle,
                      onTap: () => context.push(AppRoutes.orders),
                    ),
                    _Row(
                      icon: Icons.location_on_outlined,
                      title: AppStrings.savedAddresses,
                      subtitle: AppStrings.savedAddressesSubtitle,
                      onTap: () => context.push(AppRoutes.addresses),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const _SectionLabel(AppStrings.notificationsSection),
                _RowsCard(
                  rows: [
                    _Row(
                      icon: Icons.campaign_outlined,
                      title: AppStrings.offersSetting,
                      subtitle: AppStrings.offersSettingSubtitle,
                      onTap: () => offers.choose(!offersOn),
                      trailing: Switch(
                        value: offersOn,
                        onChanged: offers.choose,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _RowsCard(
                  rows: [
                    _Row(
                      icon: Icons.logout_rounded,
                      title: AppStrings.logout,
                      color: context.isDark
                          ? AppColors.errorTextDark
                          : AppColors.error,
                      onTap: () => _confirmLogout(context, ref),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  /// "customer" → "Customer".
  static String _capitalized(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// The user's first letter, name and phone number, on a warm glow.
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
              Container(
                width: AppSpacing.avatarLg,
                height: AppSpacing.avatarLg,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.onPicture,
                ),
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: AppTextStyles.headlineMedium(color: AppColors.white),
                ),
              ),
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

/// A small heading above a card, e.g. "ACCOUNT".
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.labelMedium(color: context.textSecondaryColor),
      ),
    );
  }
}

/// Rows in a card, with a line between them.
class _RowsCard extends StatelessWidget {
  const _RowsCard({required this.rows});

  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    return ShadowCard(
      // So that a tap ripples on top of the card's colour, not behind it.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (final (index, row) in rows.indexed) ...[
              // From where the text starts, as in most lists.
              if (index > 0)
                const Divider(
                  height: 1,
                  indent:
                      AppSpacing.lg + AppSpacing.listIconBox + AppSpacing.md,
                  endIndent: AppSpacing.lg,
                ),
              row,
            ],
          ],
        ),
      ),
    );
  }
}

/// One row: an icon in a tinted square, a title, and maybe a line below it.
/// With [onTap] it can be pressed, and has an arrow unless it has a [color].
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.color,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  /// At the right instead of the arrow, such as a switch.
  final Widget? trailing;

  /// For the icon and title instead of the normal ones, e.g. red for Logout.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? context.accentTextColor;
    final subtitle = this.subtitle;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      horizontalTitleGap: AppSpacing.md,
      leading: Container(
        width: AppSpacing.listIconBox,
        height: AppSpacing.listIconBox,
        decoration: BoxDecoration(
          color: color?.withAlpha(30) ?? context.tintColor,
          borderRadius: AppSpacing.borderRadiusMd,
        ),
        child: Icon(icon, size: AppSpacing.iconMd, color: iconColor),
      ),
      title: Text(
        title,
        style: AppTextStyles.titleSmall(
          color: color ?? context.textPrimaryColor,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: AppTextStyles.bodySmall(color: context.textSecondaryColor),
            ),
      trailing: trailing ??
          (onTap != null && color == null
              ? Icon(
                  Icons.chevron_right_rounded,
                  color: context.textSecondaryColor,
                )
              : null),
    );
  }
}
