import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the light map style (007 FR-001/FR-002, TC-11).
void main() {
  final raw = File('assets/map_styles/halalmap-light.json').readAsStringSync();
  final style = jsonDecode(raw) as Map<String, dynamic>;
  final layers = {
    for (final l in (style['layers'] as List).cast<Map<String, dynamic>>())
      l['id'] as String: l,
  };

  /// The line width at zoom 14, from an interpolate expression.
  double widthAt14(String id) {
    final stops = (layers[id]!['paint'] as Map)['line-width'] as List;
    return (stops[stops.indexOf(14) + 1] as num).toDouble();
  }

  Object? color(String id) => (layers[id]!['paint'] as Map)['line-color'];

  test('the MapTiler key is a placeholder, never a real key', () {
    final keys = RegExp(r'key=([^"&]*)').allMatches(raw).map((m) => m[1]);
    expect(keys, isNotEmpty);
    expect(keys.toSet(), {'{key}'});
  });

  test('bigger roads are wider', () {
    expect(widthAt14('road-minor'), lessThan(widthAt14('road-secondary')));
    expect(widthAt14('road-secondary'), lessThan(widthAt14('road-primary')));
    expect(widthAt14('road-primary'), lessThan(widthAt14('road-motorway')));
  });

  test('main roads differ in colour from side streets', () {
    expect(color('road-primary'), isNot(color('road-minor')));
    expect(color('road-motorway'), isNot(color('road-primary')));
  });

  test('street names show at the default zoom, side streets a bit closer', () {
    expect(layers['label-road-major']!['minzoom'], lessThanOrEqualTo(12));
    expect(layers['label-road-minor']!['minzoom'], lessThanOrEqualTo(15));
  });

  test('labels prefer the Polish name', () {
    for (final l in layers.values.where((l) => l['type'] == 'symbol')) {
      if (l['id'] == 'housenumber') continue;
      expect(
        (l['layout'] as Map)['text-field'],
        [
          'coalesce',
          ['get', 'name:pl'],
          ['get', 'name'],
        ],
        reason: '${l['id']}',
      );
    }
  });
}
