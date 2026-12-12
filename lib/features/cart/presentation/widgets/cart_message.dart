import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// A short explanation with an icon, e.g. why checking out isn't possible.
class CartMessage extends StatelessWidget {
  const CartMessage(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: AppSpacing.iconMd,
          color: context.accentTextColor,
        ),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium(color: context.textPrimaryColor),
          ),
        ),
      ],
    );
  }
}
