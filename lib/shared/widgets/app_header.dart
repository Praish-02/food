import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';

/// The espresso area at the top of a screen that has more in it than a title,
/// such as a search field. Other screens use a normal AppBar.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.child,
    this.padding = AppSpacing.paddingAllLg,
    this.roundedBottom = false,
  });

  final Widget child;

  /// Around [child], below the phone's clock.
  final EdgeInsets padding;

  /// True = rounded bottom corners instead of square ones.
  final bool roundedBottom;

  @override
  Widget build(BuildContext context) {
    // White clock and battery, because the header is dark.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.headerColor,
          borderRadius: roundedBottom ? AppSpacing.headerBorderRadius : null,
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
