import 'package:flutter/material.dart';

import '../../core/core.dart';

/// A card with a heading, and optionally a text button next to it.
class TitledCard extends StatelessWidget {
  const TitledCard({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
    required this.children,
  });

  final String title;
  final String? actionText;

  /// Null = no button.
  final VoidCallback? onAction;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.titleLarge(
                      color: context.textPrimaryColor,
                    ),
                  ),
                ),
                if (onAction != null)
                  TextButton(onPressed: onAction, child: Text(actionText!)),
              ],
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}
