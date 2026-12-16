import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The app's version from pubspec.yaml, like "1.0.0". For the About page and
/// for feedback. Empty when the phone doesn't say: nothing depends on it.
final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    return (await PackageInfo.fromPlatform()).version;
  } on Exception {
    return '';
  }
});
