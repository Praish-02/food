import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/core.dart';

/// Light or dark mode, as a switch next to the name on the profile.
///
/// Left is light mode, with a half moon on the knob: slide or tap it to the
/// right for dark mode. Right is dark mode, with a sun on the knob. The same
/// setting as the moon button on the home screen.
class LightDarkSwitch extends ConsumerWidget {
  const LightDarkSwitch({super.key});

  static const double _width = 60;
  static const double _height = 32;
  static const double _gap = 3;
  static const double _knob = _height - 2 * _gap;

  void _choose(WidgetRef ref, {required bool dark}) => ref
      .read(themeModeProvider.notifier)
      .choose(dark ? ThemeMode.dark : ThemeMode.light);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // What the app shows now, also while it follows the phone's setting.
    final isDark = context.isDark;
    const duration = AppSpacing.durationMedium;
    const curve = Curves.easeInOutCubic;

    // Screen readers hear "Dark mode, switch, on/off": its own, not part of
    // the name card.
    return Semantics(
      container: true,
      label: AppStrings.darkMode,
      toggled: isDark,
      button: true,
      excludeSemantics: true,
      onTap: () => _choose(ref, dark: !isDark),
      child: Tooltip(
        message: isDark ? AppStrings.useLightMode : AppStrings.useDarkMode,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _choose(ref, dark: !isDark),
          // Sliding works too: right for dark, left for light.
          onHorizontalDragUpdate: (details) {
            final dx = details.delta.dx;
            if (dx > 0 && !isDark) _choose(ref, dark: true);
            if (dx < 0 && isDark) _choose(ref, dark: false);
          },
          // A bigger place to tap than the switch itself.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: AnimatedContainer(
              duration: duration,
              curve: curve,
              width: _width,
              height: _height,
              padding: const EdgeInsets.all(_gap - 1), // 1 for the border
              decoration: BoxDecoration(
                color: context.tintColor,
                borderRadius: BorderRadius.circular(_height / 2),
                border: Border.all(color: context.borderColor),
              ),
              child: AnimatedAlign(
                duration: duration,
                curve: curve,
                alignment:
                    isDark ? Alignment.centerRight : Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: duration,
                  curve: curve,
                  width: _knob,
                  height: _knob,
                  decoration: BoxDecoration(
                    // A glowing sun at night, a white knob by day.
                    color: isDark ? AppColors.accentDark : AppColors.white,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.onPicture,
                  ),
                  child: AnimatedSwitcher(
                    duration: duration,
                    transitionBuilder: (child, animation) => RotationTransition(
                      turns: Tween<double>(begin: 0.5, end: 1)
                          .animate(animation),
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: Icon(
                      isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                      key: ValueKey(isDark),
                      size: AppSpacing.iconSm,
                      color: isDark
                          ? AppColors.onAccentDark
                          : AppColors.headerLight,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
