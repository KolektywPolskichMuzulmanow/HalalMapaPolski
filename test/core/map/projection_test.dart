import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/map/projection.dart';

void main() {
  const lat = 52.2297;
  const lng = 21.0122;
  const size = Size(400, 800);
  const camera = CameraSnapshot(centerLat: lat, centerLng: lng, zoom: 12);

  group('offsetLatLng', () {
    test('no offset returns the same point', () {
      final p = offsetLatLng(lat, lng, 12, Offset.zero);
      expect(p.lat, closeTo(lat, 1e-9));
      expect(p.lng, closeTo(lng, 1e-9));
    });

    test('right is east and down is south', () {
      final p = offsetLatLng(lat, lng, 12, const Offset(100, 100));
      expect(p.lng, greaterThan(lng));
      expect(p.lat, lessThan(lat));
    });

    test('a whole 512 px tile at zoom 0 is the whole world', () {
      final p = offsetLatLng(0, -180, 0, const Offset(512, 0));
      expect(p.lng, closeTo(180, 1e-9));
    });

    test('one zoom level halves the distance', () {
      final near = offsetLatLng(lat, lng, 13, const Offset(100, 0));
      final far = offsetLatLng(lat, lng, 12, const Offset(100, 0));
      expect((far.lng - lng) / (near.lng - lng), closeTo(2, 1e-6));
    });
  });

  group('cameraCenterFor', () {
    test('without padding the camera points at the place', () {
      final c = cameraCenterFor(lat, lng, 15, EdgeInsets.zero);
      expect(c.lat, closeTo(lat, 1e-9));
    });

    test('puts the place in the middle of the uncovered area', () {
      const padding = EdgeInsets.only(top: 100, bottom: 300);
      final c = cameraCenterFor(lat, lng, 15, padding);
      final free = visibleBounds(
        CameraSnapshot(centerLat: c.lat, centerLng: c.lng, zoom: 15),
        size,
        padding,
      );
      expect(c.lat, lessThan(lat), reason: 'camera moves below the place');
      expect((free.north + free.south) / 2, closeTo(lat, 1e-4));
      expect((free.east + free.west) / 2, closeTo(lng, 1e-9));
    });
  });

  group('visibleBounds', () {
    test('surrounds the camera centre', () {
      final b = visibleBounds(camera, size);
      expect(b.contains(lat, lng), isTrue);
      expect(b.north, greaterThan(b.south));
      expect(b.east, greaterThan(b.west));
      expect(b.contains(54.35, 18.64), isFalse);
    });

    test('padding cuts off what is covered', () {
      final full = visibleBounds(camera, size);
      final cut =
          visibleBounds(camera, size, const EdgeInsets.only(bottom: 200));
      expect(cut.south, greaterThan(full.south));
      expect(cut.north, closeTo(full.north, 1e-9));
    });
  });
}
