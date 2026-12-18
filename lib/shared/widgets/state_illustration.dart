import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';

/// The picture above an error or an empty list: an icon on a white (at night
/// charcoal) disc, in a soft rose halo. The same on every screen.
class StateIllustration extends StatelessWidget {
  const StateIllustration({super.key, required this.icon, this.size = 112});

  final IconData icon;

  /// The width of the halo. The disc and the icon grow with it.
  final double size;

  @override
  Widget build(BuildContext context) {
    final disc = size * 0.66;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.tintColor,
        ),
        child: Container(
          width: disc,
          height: disc,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.cardColor,
            boxShadow: context.cardShadow,
            border: context.isDark
                ? Border.all(color: context.borderColor)
                : null,
          ),
          child: Icon(
            icon,
            size: disc * 0.48,
            color: context.accentTextColor,
          ),
        ),
      ),
    );
  }
}

/// The text under a [StateIllustration]: a title and an optional line.
class StateText extends StatelessWidget {
  const StateText({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      // Short lines are easier to read on a tablet too.
      constraints: const BoxConstraints(maxWidth: 340),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSmall(color: context.textPrimaryColor),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(
                color: context.textSecondaryColor,
              ),
            ),
        ],
      ),
    );
  }
}
