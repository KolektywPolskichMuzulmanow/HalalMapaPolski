import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The Android app asks only for what it uses (constitution §1.7). Google Play
/// also restricts READ_MEDIA_IMAGES to apps that need the whole photo library.
void main() {
  test('AndroidManifest lists only location and network permissions', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final permissions =
        RegExp(r'<uses-permission android:name="android\.permission\.(\w+)"')
            .allMatches(manifest)
            .map((match) => match.group(1));

    expect(permissions, {
      'ACCESS_COARSE_LOCATION',
      'ACCESS_FINE_LOCATION',
      'INTERNET',
      'ACCESS_NETWORK_STATE',
    });
  });
}
