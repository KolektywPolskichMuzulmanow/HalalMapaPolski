import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/location/location_service.dart';

import 'maplibre_engine.dart';
import 'projection.dart';

/// Initial camera target (003-map-screen contracts/map_engine.md).
class CameraTarget {
  const CameraTarget({
    required this.lat,
    required this.lng,
    required this.zoom,
  });
  final double lat;
  final double lng;
  final double zoom;
}

/// One pin. [icon] is a key of the images passed to [MapEngine.buildMap].
@immutable
class MapMarker {
  const MapMarker({
    required this.id,
    required this.lat,
    required this.lng,
    required this.icon,
  });
  final String id;
  final double lat;
  final double lng;
  final String icon;

  @override
  bool operator ==(Object other) =>
      other is MapMarker &&
      other.id == id &&
      other.lat == lat &&
      other.lng == lng &&
      other.icon == icon;

  @override
  int get hashCode => Object.hash(id, lat, lng, icon);
}

/// Thin abstraction over the map engine so the feature depends on an interface
/// (swappable provider, fakeable in widget tests). The public API is
/// **maplibre-free** — only `maplibre_engine.dart` imports `maplibre_gl`.
///
/// Pins, clusters and the user dot are drawn by the engine, inside the map, so
/// a drag that starts on one still pans the map (007 FR-003). Markers, the
/// selection, the user location and the camera may be set at any time; the
/// engine applies them once the map is ready.
abstract class MapEngine {
  /// Builds the map surface with the custom style.
  ///
  /// [loadIcons] returns the pin images (PNG bytes at the device's pixel
  /// density) by icon name. [onCameraChanged] fires during and after every
  /// camera move. [attributionBottom] lifts the attribution button clear of
  /// whatever covers the bottom of the map.
  Widget buildMap({
    required CameraTarget initialCamera,
    required String styleJson,
    required Future<Map<String, Uint8List>> Function() loadIcons,
    required void Function(CameraSnapshot camera) onCameraChanged,
    void Function(String markerId)? onTapMarker,
    void Function(double lat, double lng)? onTapCluster,
    VoidCallback? onTapMap,
    double attributionBottom = 0,
  });

  /// Moves the camera so the point lands in the middle of the area left free
  /// by [padding]. Keeps the zoom when [zoom] is null; jumps when [animate] is
  /// false (reduced motion). Before the map is ready the last call wins, and
  /// the map opens there.
  Future<void> flyTo({
    required double lat,
    required double lng,
    double? zoom,
    EdgeInsets padding = EdgeInsets.zero,
    bool animate = true,
  });

  /// Replaces all pins. Nearby ones are clustered by the engine.
  Future<void> setMarkers(List<MapMarker> markers);

  /// Shows [marker] enlarged above everything else, clustered or not.
  Future<void> setSelectedMarker(MapMarker? marker);

  /// Shows the user dot, or hides it when [location] is null.
  Future<void> setUserLocation(LatLng? location);

  /// Current camera zoom; the last known value before the map is ready.
  double get zoom;
}

/// The app's map engine. Overridden with a `FakeMapEngine` in widget tests
/// (003-map-screen R15).
final mapEngineProvider = Provider<MapEngine>((ref) => MapLibreEngine());
