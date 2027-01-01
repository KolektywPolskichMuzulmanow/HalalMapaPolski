import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every place the app's name is defined must carry the corrected name and
/// never the old "Polskie" (006 FR-001/FR-002, SC-1).
void main() {
  const expected = {
    'pl': 'Halal Mapa Polski',
    'en': 'Halal Map Poland',
    'ar': 'خريطة حلال بولندا',
  };

  String read(String path) => File(path).readAsStringSync();

  group('in-app (ARB)', () {
    for (final MapEntry(key: locale, value: name) in expected.entries) {
      test('app_$locale.arb', () {
        final arb = jsonDecode(read('lib/l10n/app_$locale.arb'))
            as Map<String, dynamic>;
        expect(arb['appTitle'], name);
        expect(
          arb['footerCopyright'],
          '© 2025–2026 Kolektyw Polskich Muzułmanów',
        );
        final values = arb.values.whereType<String>();
        expect(values.where((v) => v.contains('Polskie')), isEmpty);
      });
    }
  });

  group('home-screen label', () {
    test('Android strings.xml (default = Polish)', () {
      String appName(String dir) =>
          RegExp(r'<string name="app_name">(.+?)</string>')
              .firstMatch(read('android/app/src/main/res/$dir/strings.xml'))!
              .group(1)!;
      expect(appName('values'), expected['pl']);
      expect(appName('values-en'), expected['en']);
      expect(appName('values-ar'), expected['ar']);
      expect(
        read('android/app/src/main/AndroidManifest.xml'),
        contains('android:label="@string/app_name"'),
      );
    });

    test('iOS Info.plist default + InfoPlist.strings per language', () {
      expect(
        read('ios/Runner/Info.plist'),
        contains(
          '<key>CFBundleDisplayName</key>\n\t\t<string>Halal Mapa Polski</string>',
        ),
      );
      for (final MapEntry(key: locale, value: name) in expected.entries) {
        expect(
          read('ios/Runner/$locale.lproj/InfoPlist.strings'),
          contains('"CFBundleDisplayName" = "$name";'),
        );
      }
    });

    test('no "Polskie" in any platform label file', () {
      final files = [
        'ios/Runner/Info.plist',
        'android/app/src/main/AndroidManifest.xml',
        for (final dir in ['values', 'values-en', 'values-ar'])
          'android/app/src/main/res/$dir/strings.xml',
        for (final locale in expected.keys)
          'ios/Runner/$locale.lproj/InfoPlist.strings',
      ];
      for (final f in files) {
        expect(read(f), isNot(contains('Polskie')), reason: f);
      }
    });
  });
}
