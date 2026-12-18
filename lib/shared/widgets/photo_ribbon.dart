import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_tag.dart';

/// The photo tag from the admin panel, e.g. "Free delivery", as a rose band
/// on the left edge of a big photo. It fades out to the right, so the photo
/// shows through at its end. Put it in a [Positioned] with a left and right:
/// it is as wide as its text, up to that width.
class PhotoRibbon extends StatelessWidget {
  const PhotoRibbon({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final rose = context.accentColor;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs + 1,
          AppSpacing.xxl,
          AppSpacing.xs + 1,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [rose, rose, rose.withAlpha(0)],
            stops: const [0, 0.72, 1],
          ),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelMedium(color: AppColors.white)
              .copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// The same photo tag next to a small photo, where a band doesn't fit: a
/// small rose label.
class PhotoTagLabel extends StatelessWidget {
  const PhotoTagLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppTag(label: text, color: context.accentColor);
  }
}
