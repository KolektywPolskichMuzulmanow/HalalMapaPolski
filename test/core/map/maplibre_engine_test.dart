import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/map/map_engine.dart';
import 'package:halal_map_polskie/core/map/maplibre_engine.dart';

import '../../support/fake_maplibre_platform.dart';

void main() {
  late FakeMapLibrePlatform native;
  late MapLibreEngine engine;

  setUp(() {
    native = FakeMapLibrePlatform.install();
    engine = MapLibreEngine();
  });
  tearDown(() => native.uninstall());

  Future<void> pumpMap(WidgetTester tester) => tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: engine.buildMap(
            initialCamera: const CameraTarget(lat: 52.23, lng: 21.01, zoom: 12),
            styleJson: '{}',
            loadIcons: () async => {'pin': Uint8List(0)},
            onCameraChanged: (_) {},
          ),
        ),
      );

  group('camera moves', () {
    testWidgets('asked for before the map exists happen once it does',
        (tester) async {
      await pumpMap(tester);
      await engine.flyTo(lat: 54.35, lng: 18.64);
      await engine.flyTo(lat: 50.06, lng: 19.94, zoom: 15);
      expect(native.moves, isEmpty);
      expect(engine.zoom, 15);

      native.create();
      await tester.pump();
      final (how, update) = native.moves.single;
      expect(how, 'jump');
      expect(update, [
        'newLatLngZoom',
        [closeTo(50.06, 1e-9), closeTo(19.94, 1e-9)],
        15.0,
      ]);
    });

    testWidgets('are animated once the map is there', (tester) async {
      await pumpMap(tester);
      native.create();
      await tester.pump();
      expect(native.moves, isEmpty);

      await engine.flyTo(lat: 50.06, lng: 19.94);
      expect(native.moves.single.$1, 'animate');
    });
  });

  testWidgets('pins and clusters share no source with text (FR-009)',
      (tester) async {
    await pumpMap(tester);
    native.create();
    await tester.pump();
    native.loadStyle();
    await tester.pump();

    // The plugin adds empty layers of its own.
    final own = native.layers.values.where((l) => l.source.startsWith('hmp-'));
    bool hasText(FakeLayer l) => l.properties.containsKey('text-field');
    final text = {for (final l in own.where(hasText)) l.source};
    final shapes = {
      for (final l in own)
        if (!hasText(l)) l.source,
    };
    expect(text, hasLength(1));
    expect(shapes, isNotEmpty);
    expect(text.intersection(shapes), isEmpty);

    await engine.setMarkers(const [
      MapMarker(id: 'a', lat: 52.2, lng: 21, icon: 'pin'),
    ]);
    final pins = native.layers['hmp-pins']!.source;
    final numbers = text.single;
    expect((native.data[pins]! as Map)['features'], hasLength(1));
    expect(native.data[numbers], native.data[pins]);
  });
}
