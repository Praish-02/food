import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/menu_item.dart';

/// One section of the menu, for a CustomScrollView: its title and dishes on
/// a band as wide as the screen, with a line between the dishes. Dishes are
/// only built when they are (almost) visible.
class MenuSection extends StatelessWidget {
  const MenuSection({
    super.key,
    required this.title,
    required this.items,
    required this.itemBuilder,
    this.colorIndex = 0,
    this.entrance,
  });

  /// Shown as a coloured tag. Empty = no title.
  final String title;
  final List<MenuItem> items;
  final Widget Function(MenuItem item) itemBuilder;

  /// Picks the colour of the title from [AppColors.sectionTags]: give each
  /// section of the menu its own place, so that the colours take turns.
  final int colorIndex;

  /// Goes from 0 to 1 once, when the menu appears: the dishes fade in and
  /// rise into place one after the other. Null = no animation.
  final Animation<double>? entrance;

  @override
  Widget build(BuildContext context) {
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border.symmetric(
          horizontal: BorderSide(color: context.borderColor),
        ),
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          if (title.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              sliver: SliverToBoxAdapter(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _SectionTag(title: title, colors: _colors),
                ),
              ),
            ),
          SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(
              height: 1,
              indent: AppSpacing.lg,
              endIndent: AppSpacing.lg,
            ),
            itemBuilder: (_, index) => _appear(index, items[index]),
          ),
        ],
      ),
    );
  }

  ({Color light, Color dark}) get _colors => AppColors
      .sectionTags[colorIndex % AppColors.sectionTags.length];

  Widget _appear(int index, MenuItem item) {
    final row = KeyedSubtree(
      key: ValueKey(item.id),
      child: itemBuilder(item),
    );
    final entrance = this.entrance;
    if (entrance == null) return row;
    // Each dish starts a little after the one above it, and after the
    // restaurant's card above the menu.
    final start = math.min(0.1 + index * 0.12, 0.5);
    return EntranceTransition(
      animation: entrance,
      start: start,
      end: start + 0.5,
      child: row,
    );
  }
}

/// The title of a section as a tag: a coloured dot and text on a
/// see-through version of the same colour.
class _SectionTag extends StatelessWidget {
  const _SectionTag({required this.title, required this.colors});

  final String title;
  final ({Color light, Color dark}) colors;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final color = isDark ? colors.dark : colors.light;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        // 10% and 16%: the text can be read on it (at least 4.5 : 1).
        color: color.withAlpha(isDark ? 41 : 26),
        borderRadius: AppSpacing.borderRadiusRound,
        border: Border.all(color: color.withAlpha(isDark ? 90 : 64)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          Container(
            width: AppSpacing.sm,
            height: AppSpacing.sm,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Flexible(
            child: Text(
              title,
              style: AppTextStyles.titleLarge(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
