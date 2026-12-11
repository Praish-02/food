import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Wrapper around [CachedNetworkImage] for Cloudinary-served images.
/// Provides consistent placeholder, error, and border-radius styling.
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
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final double? borderRadius;
  final BoxFit fit;
  final IconData? placeholderIcon;
  final IconData? errorIcon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.cardDark : AppColors.paleGrey;

    Widget image = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, _) => Container(
        width: width,
        height: height,
        color: bgColor,
        child: Center(
          child: Icon(
            placeholderIcon ?? Icons.restaurant_rounded,
            size: 32,
            color: AppColors.mediumGrey.withAlpha(120),
          ),
        ),
      ),
      errorWidget: (_, _, _) => Container(
        width: width,
        height: height,
        color: bgColor,
        child: Center(
          child: Icon(
            errorIcon ?? Icons.broken_image_rounded,
            size: 32,
            color: AppColors.mediumGrey.withAlpha(120),
          ),
        ),
      ),
    );

    if (borderRadius != null && borderRadius! > 0) {
      image = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius!),
        child: image,
      );
    }

    return image;
  }
}
