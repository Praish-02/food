import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';

/// The one way to show a picture from the server. Keeps it on the phone, so
/// it isn't downloaded again, and shows an icon while it loads, when it fails
/// and when there is no picture at all ([imageUrl] is null).
class AppCachedImage extends StatelessWidget {
  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
    this.placeholderIcon,
    this.errorIcon,
    this.iconSize = AppSpacing.iconXxl,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final double? borderRadius;
  final BoxFit fit;
  final IconData? placeholderIcon;
  final IconData? errorIcon;

  /// Size of the icon that takes the place of the picture.
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final noImage = _iconBox(
      context,
      placeholderIcon ?? Icons.restaurant_rounded,
    );

    Widget image = url == null || url.isEmpty
        ? noImage
        : CachedNetworkImage(
            imageUrl: url,
            width: width,
            height: height,
            fit: fit,
            placeholder: (_, _) => noImage,
            errorWidget: (_, _, _) =>
                _iconBox(context, errorIcon ?? Icons.broken_image_rounded),
          );

    if (borderRadius != null && borderRadius! > 0) {
      image = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius!),
        child: image,
      );
    }

    return image;
  }

  Widget _iconBox(BuildContext context, IconData icon) => Container(
        width: width,
        height: height,
        color: context.tintColor,
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: iconSize,
          color: AppColors.mediumGrey.withAlpha(120),
        ),
      );
}
