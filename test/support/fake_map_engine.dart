import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:halal_map_polskie/core/location/location_service.dart';
import 'package:halal_map_polskie/core/map/map_engine.dart';
import 'package:halal_map_polskie/core/map/projection.dart';

/// Headless [MapEngine] for widget tests: renders a plain box, records what it
/// is told to draw and where the camera is sent, and lets a test act as the
/// user with [tapMarker], [tapCluster], [tapMap] and [moveCamera]
/// (003-map-screen R15).
class FakeMapEngine implements MapEngine {
  static const surfaceKey = ValueKey('fake-map-surface');

  final flyToCalls = <({
    double lat,
    double lng,
    double? zoom,
    EdgeInsets padding,
    bool animate,
  })>[];
  List<MapMarker> markers = const [];
  MapMarker? selected;
  LatLng? userLocation;
  double attributionBottom = 0;

  @override
  double zoom = 12;

  late void Function(CameraSnapshot camera) _onCameraChanged;
  void Function(String markerId)? _onTapMarker;
  void Function(double lat, double lng)? _onTapCluster;
  VoidCallback? _onTapMap;

  void tapMarker(String id) => _onTapMarker!(id);
  void tapCluster(double lat, double lng) => _onTapCluster!(lat, lng);
  void tapMap() => _onTapMap!();

  void moveCamera(double lat, double lng, {double? zoom}) {
    this.zoom = zoom ?? this.zoom;
    _onCameraChanged(
      CameraSnapshot(centerLat: lat, centerLng: lng, zoom: this.zoom),
    );
  }

  @override
  Widget buildMap({
    required CameraTarget initialCamera,
    required String styleJson,
    required Future<Map<String, Uint8List>> Function() loadIcons,
    required void Function(CameraSnapshot camera) onCameraChanged,
    void Function(String markerId)? onTapMarker,
    void Function(double lat, double lng)? onTapCluster,
    VoidCallback? onTapMap,
    double attributionBottom = 0,
  }) {
    zoom = initialCamera.zoom;
    this.attributionBottom = attributionBottom;
    _onCameraChanged = onCameraChanged;
    _onTapMarker = onTapMarker;
    _onTapCluster = onTapCluster;
    _onTapMap = onTapMap;
    return const ColoredBox(
      key: surfaceKey,
      color: Color(0xFFF3E7D3),
      child: SizedBox.expand(),
    );
  }

  @override
  Future<void> flyTo({
    required double lat,
    required double lng,
    double? zoom,
    EdgeInsets padding = EdgeInsets.zero,
    bool animate = true,
  }) async {
    flyToCalls.add(
      (lat: lat, lng: lng, zoom: zoom, padding: padding, animate: animate),
    );
    if (zoom != null) this.zoom = zoom;
  }

  @override
  Future<void> setMarkers(List<MapMarker> markers) async =>
      this.markers = markers;

  @override
  Future<void> setSelectedMarker(MapMarker? marker) async => selected = marker;

  @override
  Future<void> setUserLocation(LatLng? location) async =>
      userLocation = location;
}
