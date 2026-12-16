import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/shared/shared.dart';

const cloudinary = 'https://res.cloudinary.com/demo/image/upload/';

void main() {
  group('sizedUrl', () {
    test('asks Cloudinary for a small WebP copy', () {
      expect(
        sizedUrl('${cloudinary}v1/media/menu_items/dosa_ab12cd', 400),
        '${cloudinary}c_limit,w_400,q_auto,f_webp/v1/media/menu_items/dosa_ab12cd',
      );
      // A type at the end would win over f_webp.
      expect(
        sizedUrl('${cloudinary}v1/media/dosa.JPG', 200),
        '${cloudinary}c_limit,w_200,q_auto,f_webp/v1/media/dosa',
      );
    });

    test('leaves other addresses as they are', () {
      for (final url in [
        'http://172.16.0.5:8000/media/menu_items/dosa.jpg',
        'https://res.cloudinary.com/demo/video/upload/v1/a.mp4',
        '',
      ]) {
        expect(sizedUrl(url, 400), url);
      }
    });
  });

  testWidgets('AppCachedImage asks for a copy as big as it is shown',
      (tester) async {
    Future<CachedNetworkImage> show({
      double? width,
      double? height,
      double screenWidth = 400,
      double pixelRatio = 3,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(screenWidth, 800),
              devicePixelRatio: pixelRatio,
            ),
            child: Center(
              child: AppCachedImage(
                imageUrl: '${cloudinary}v1/dosa',
                width: width,
                height: height,
              ),
            ),
          ),
        ),
      );
      return tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
    }

    for (final (width, height, screenWidth, pixelRatio, asked) in [
      (24.0, 24.0, 400.0, 3.0, 200), // 72 pixels
      (80.0, 80.0, 400.0, 3.0, 400), // 240
      (168.0, 110.0, 400.0, 3.0, 800), // 504: the longer side counts
      (double.infinity, 160.0, 400.0, 2.75, 1200), // as wide as the screen: 1100
      (null, null, 360.0, 2.0, 800), // no size: as wide as the screen, 720
      (null, null, 800.0, 3.0, 1200), // never more
    ]) {
      final image = await show(
        width: width,
        height: height,
        screenWidth: screenWidth,
        pixelRatio: pixelRatio,
      );
      final reason = '$width × $height on $screenWidth × $pixelRatio';
      expect(image.imageUrl, contains('w_$asked,'), reason: reason);
      expect(image.memCacheWidth, asked, reason: reason);
    }
  });
}
