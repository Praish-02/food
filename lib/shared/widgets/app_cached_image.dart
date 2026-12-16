import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/extensions/context_extensions.dart';

/// The one way to show a picture from the server. Keeps it on the phone, so
/// it isn't downloaded again, and shows an icon while it loads, when it fails
/// and when there is no picture at all ([imageUrl] is null).
///
/// From Cloudinary it asks for a copy only as big as the picture is shown
/// (see [sizedUrl]), not the whole photo.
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

  /// Also decides how big a copy is asked for. Without it (or with
  /// double.infinity) that is as wide as the screen.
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
    final pixels = _pixels(context);

    Widget image = url == null || url.isEmpty
        ? noImage
        : CachedNetworkImage(
            imageUrl: sizedUrl(url, pixels),
            cacheManager: _pictures,
            // Not bigger in the phone's memory either, also when a server
            // sends the whole photo.
            memCacheWidth: pixels,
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

  /// How many pixels wide the copy should be: as wide as the picture is
  /// shown, in the phone's own pixels, rounded up to one of [_widths].
  int _pixels(BuildContext context) {
    final shownWidth = width;
    final shownHeight = height;
    final shown = shownWidth == null || !shownWidth.isFinite
        ? MediaQuery.sizeOf(context).width
        // The longer side, so a picture that is cut to fit stays sharp.
        : math.max(
            shownWidth,
            shownHeight != null && shownHeight.isFinite ? shownHeight : 0,
          );
    final needed = shown * MediaQuery.devicePixelRatioOf(context);
    return _widths.firstWhere(
      (pixels) => pixels >= needed,
      orElse: () => _widths.last,
    );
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

/// Where pictures are kept on the phone: one that wasn't shown for 60 days
/// goes, and so do the oldest above 500. The same place as before, so the
/// pictures that are already there are cleaned up too.
final _pictures = CacheManager(
  Config(
    DefaultCacheManager.key,
    stalePeriod: const Duration(days: 60),
    maxNrOfCacheObjects: 500,
  ),
);

/// The widths that are asked for. Only a few, so that one copy fits many
/// places and Cloudinary makes few copies.
const _widths = [200, 400, 800, 1200];

final _cloudinary = RegExp(
  r'^(https?://res\.cloudinary\.com/[^/]+/image/upload/)(.+)$',
);
final _fileType = RegExp(r'\.(jpe?g|png|webp|gif)$', caseSensitive: false);

/// The address of a copy of a Cloudinary picture that is at most [width]
/// pixels wide: WebP, which is smaller than JPG and every phone can show,
/// in the lowest quality that still looks the same. Cloudinary makes it at
/// the first request and keeps it. Other addresses, like a server on your
/// PC, stay as they are. The server does the same in photos/sizes.py.
String sizedUrl(String url, int width) {
  final match = _cloudinary.firstMatch(url);
  if (match == null) return url;
  // A type at the end (.jpg) would win over f_webp.
  final photo = match[2]!.replaceFirst(_fileType, '');
  return '${match[1]}c_limit,w_$width,q_auto,f_webp/$photo';
}
