import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';

/// The app's sign: a delivery scooter on a rounded accent square. On the
/// splash and the About page.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.accentColor,
        borderRadius: BorderRadius.circular(size / 4),
      ),
      child: Icon(
        Icons.delivery_dining_rounded,
        size: size * AppSpacing.iconGiant / 96,
        color: context.onAccentColor,
      ),
    );
  }
}
