import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/branding/app_name.dart';

void main() {
  test('Polish system locale → Halal Mapa Polski', () {
    expect(appNameFor(const Locale('pl')), 'Halal Mapa Polski');
    expect(appNameFor(const Locale('pl', 'PL')), 'Halal Mapa Polski');
  });

  test('English system locale → Halal Map Poland', () {
    expect(appNameFor(const Locale('en')), 'Halal Map Poland');
    expect(appNameFor(const Locale('en', 'US')), 'Halal Map Poland');
  });

  test('Arabic system locale → خريطة حلال بولندا', () {
    expect(appNameFor(const Locale('ar')), 'خريطة حلال بولندا');
  });

  test('unsupported system locale falls back to Polish (FA-2)', () {
    expect(appNameFor(const Locale('de')), 'Halal Mapa Polski');
    expect(appNameFor(const Locale('uk', 'UA')), 'Halal Mapa Polski');
  });
}
