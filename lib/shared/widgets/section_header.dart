import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';

/// Title above a group of things, with an optional link such as "See all".
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
  });

  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.paddingHorizontalLg,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.headlineSmall(
                color: context.textPrimaryColor,
              ),
            ),
          ),
          if (actionText != null)
            TextButton.icon(
              onPressed: onAction,
              label: Text(actionText!),
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: AppSpacing.iconSm,
              ),
              iconAlignment: IconAlignment.end,
            ),
        ],
      ),
    );
  }
}
