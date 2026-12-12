import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';

/// +/- quantity control used on menu items and the cart screen.
class QuantityButton extends StatelessWidget {
  const QuantityButton({
    super.key,
    required this.quantity,
    this.onIncrement,
    this.onDecrement,
    this.compact = false,
    this.minQuantity = 0,
    this.maxQuantity = 20,
  });

  final int quantity;

  /// Null = adding isn't possible: the button is grey.
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final bool compact;
  final int minQuantity;
  final int maxQuantity;

  @override
  Widget build(BuildContext context) {
    // If quantity is 0, show just an "ADD" button
    if (quantity <= 0) {
      return _AddButton(onPressed: onIncrement, compact: compact);
    }

    final size = compact ? 28.0 : 32.0;
    final iconSize = compact ? 16.0 : 18.0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppSpacing.borderRadiusSm,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(40),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrement
          _QuantityIconButton(
            icon: quantity <= minQuantity + 1
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            onPressed: onDecrement,
            size: size,
            iconSize: iconSize,
          ),

          // Count
          Container(
            constraints: BoxConstraints(minWidth: compact ? 28 : 32),
            alignment: Alignment.center,
            child: Text(
              '$quantity',
              style: AppTextStyles.labelLarge(color: AppColors.white),
            ),
          ),

          // Increment
          _QuantityIconButton(
            icon: Icons.add_rounded,
            onPressed: quantity < maxQuantity ? onIncrement : null,
            size: size,
            iconSize: iconSize,
          ),
        ],
      ),
    );
  }
}

/// The initial "ADD" button shown when quantity is 0.
class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.onPressed,
    required this.compact,
  });

  final VoidCallback? onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final color = isEnabled ? AppColors.primary : context.textTertiaryColor;

    return Semantics(
      container: true, // a button of its own for screen readers
      button: true,
      enabled: isEnabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppSpacing.borderRadiusSm,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? AppSpacing.md : AppSpacing.lg,
              vertical: compact ? AppSpacing.xs : AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 1.5),
              borderRadius: AppSpacing.borderRadiusSm,
              color: isEnabled ? AppColors.primarySurface : null,
            ),
            child: Text(
              AppStrings.addToCart,
              style: AppTextStyles.labelLarge(color: color),
            ),
          ),
        ),
      ),
    );
  }
}

/// Single icon button within the quantity control.
class _QuantityIconButton extends StatelessWidget {
  const _QuantityIconButton({
    required this.icon,
    required this.onPressed,
    required this.size,
    required this.iconSize,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: iconSize, color: AppColors.white),
        padding: EdgeInsets.zero,
        constraints: BoxConstraints(
          maxWidth: size,
          maxHeight: size,
        ),
      ),
    );
  }
}
