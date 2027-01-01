import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Source scan guarding the 006 restyle: only the two bundled weights, no
/// italics, and no references to the retired font families (FR-011, FR-017).
void main() {
  final sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.replaceAll(r'\', '/').contains('/generated/'))
      .toList();

  List<String> offenders(RegExp pattern) => [
        for (final f in sources)
          if (pattern.hasMatch(f.readAsStringSync())) f.path,
      ];

  test('scans the app sources', () {
    expect(sources, isNotEmpty);
  });

  test('only FontWeight.w400 and w700 are used (the bundled weights)', () {
    expect(offenders(RegExp(r'FontWeight\.w[1235689]00')), isEmpty);
  });

  test('no italic text', () {
    expect(offenders(RegExp(r'FontStyle\.italic')), isEmpty);
  });

  test('no gradients: surfaces are flat colour (FR-017, TC-7)', () {
    expect(
      offenders(RegExp(r'(Linear|Radial|Sweep)Gradient\(')),
      isEmpty,
    );
  });

  test('no decorative motion primitives or frosted glass (FR-017)', () {
    expect(
      offenders(
        RegExp(
          r'PressableScale|FadeRiseIn|GeometricMotif|SoftBg|BackdropFilter',
        ),
      ),
      isEmpty,
    );
  });

  test('no retired font families', () {
    expect(
      offenders(
        RegExp(r"HmpFonts\.(display|mono)|PlusJakartaSans|'Lora'|'Amiri'"),
      ),
      isEmpty,
    );
  });
}
