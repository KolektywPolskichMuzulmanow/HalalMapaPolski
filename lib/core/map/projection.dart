import 'dart:math' as math;

import 'package:flutter/widgets.dart' show EdgeInsets, Offset, Size;

/// The map camera at one moment. The map is always north-up and flat (rotate
/// and tilt gestures are off), so centre and zoom describe it completely.
class CameraSnapshot {
  const CameraSnapshot({
    required this.centerLat,
    required this.centerLng,
    required this.zoom,
  });
  final double centerLat;
  final double centerLng;
  final double zoom;
}

/// A latitude/longitude box — maplibre-free so callers don't depend on the
/// plugin.
class GeoBounds {
  const GeoBounds({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });
  final double south;
  final double west;
  final double north;
  final double east;

  bool contains(double lat, double lng) =>
      lat >= south && lat <= north && lng >= west && lng <= east;
}

const double _tileSize = 512.0;

double _worldSize(double zoom) => _tileSize * math.pow(2.0, zoom);

double _projX(double lng) => (lng + 180.0) / 360.0;

double _projY(double lat) {
  final s = math.sin(lat * math.pi / 180.0).clamp(-0.9999, 0.9999);
  return 0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi);
}

double _unprojX(double x) => x * 360.0 - 180.0;

double _unprojY(double y) {
  final n = math.pi * (1 - 2 * y);
  final sinh = (math.exp(n) - math.exp(-n)) / 2;
  return math.atan(sinh) * 180.0 / math.pi;
}

/// The point that sits [offset] logical pixels right of and below [lat]/[lng]
/// on a map at [zoom] (Web Mercator, 512 px tiles — MapLibre's projection).
({double lat, double lng}) offsetLatLng(
  double lat,
  double lng,
  double zoom,
  Offset offset,
) {
  final world = _worldSize(zoom);
  return (
    lat: _unprojY(_projY(lat) + offset.dy / world),
    lng: _unprojX(_projX(lng) + offset.dx / world),
  );
}

/// Where the camera must point so that [lat]/[lng] lands in the middle of the
/// area left free by [padding] (search bar above, sheet or card below).
({double lat, double lng}) cameraCenterFor(
  double lat,
  double lng,
  double zoom,
  EdgeInsets padding,
) =>
    offsetLatLng(
      lat,
      lng,
      zoom,
      Offset(
        (padding.right - padding.left) / 2,
        (padding.bottom - padding.top) / 2,
      ),
    );

/// The bounds shown by [camera] in a viewport of [size], minus [padding].
GeoBounds visibleBounds(
  CameraSnapshot camera,
  Size size, [
  EdgeInsets padding = EdgeInsets.zero,
]) {
  final topLeft = offsetLatLng(
    camera.centerLat,
    camera.centerLng,
    camera.zoom,
    Offset(-size.width / 2 + padding.left, -size.height / 2 + padding.top),
  );
  final bottomRight = offsetLatLng(
    camera.centerLat,
    camera.centerLng,
    camera.zoom,
    Offset(size.width / 2 - padding.right, size.height / 2 - padding.bottom),
  );
  return GeoBounds(
    south: bottomRight.lat,
    west: topLeft.lng,
    north: topLeft.lat,
    east: bottomRight.lng,
  );
}
