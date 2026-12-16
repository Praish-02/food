import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';

/// A small heading above a card, e.g. "MORE".
class SettingsSectionLabel extends StatelessWidget {
  const SettingsSectionLabel(this.text, {super.key});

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

/// Rows in a card, with a line between them. The profile, account and
/// settings pages are made of these.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.rows});

  final List<SettingsRow> rows;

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
/// With [onTap] it can be pressed, and has an arrow unless [arrow] is false
/// or there is a [trailing] widget.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.color,
    this.trailing,
    this.arrow = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  /// At the right instead of the arrow, such as a switch.
  final Widget? trailing;

  /// For the icon and title instead of the normal ones, e.g. red for Logout.
  final Color? color;

  /// False for a row that opens a question instead of a page, like Logout.
  final bool arrow;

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
          (onTap != null && arrow
              ? Icon(
                  Icons.chevron_right_rounded,
                  color: context.textSecondaryColor,
                )
              : null),
    );
  }
}

/// Red in light mode, a lighter red in dark mode, where the normal red is
/// too dark to read: for Logout and Delete account.
extension DangerColor on BuildContext {
  Color get dangerColor => isDark ? AppColors.errorTextDark : AppColors.error;
}
