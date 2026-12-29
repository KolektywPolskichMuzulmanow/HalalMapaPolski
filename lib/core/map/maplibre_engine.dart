import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:halal_map_polskie/core/location/distance.dart';
import 'package:halal_map_polskie/core/location/location_service.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as ml;

import 'map_engine.dart';
import 'projection.dart';

/// MapLibre-backed [MapEngine] (003-map-screen R2). The native view cannot
/// render in widget tests, so tests use `FakeMapEngine` instead.
class MapLibreEngine implements MapEngine {
  static const _places = 'hmp-places';

  /// The same places again, for the numbers on the clusters. MapLibre draws a
  /// source's tile only once the font for all its text has loaded, so numbers
  /// in [_places] would hide its pins while the font is missing (007 FR-009).
  static const _numbers = 'hmp-cluster-numbers';
  static const _selection = 'hmp-selection';
  static const _user = 'hmp-user';

  static const _pinLayer = 'hmp-pins';
  static const _clusterLayer = 'hmp-clusters';
  static const _selectedLayer = 'hmp-selected-pin';

  /// Country overview to single building (007 FR-007).
  static const _zoomRange = ml.MinMaxZoomPreference(4, 19);

  /// Above this zoom every place has its own pin.
  static const double _clusterMaxZoom = 14;

  static const _selectedScale = 1.18;
  static const _cameraDuration = Duration(milliseconds: 450);

  ml.MapLibreMapController? _controller;
  bool _layersReady = false;
  double _lastZoom = kDefaultZoom;

  /// The last camera move asked for before there was a map to move.
  ml.CameraUpdate? _pendingMove;

  List<MapMarker> _markers = const [];
  MapMarker? _selected;
  LatLng? _userLocation;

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
    _controller = null;
    _layersReady = false;
    _pendingMove = null;
    _lastZoom = initialCamera.zoom;

    void emit(ml.CameraPosition pos) {
      _lastZoom = pos.zoom;
      onCameraChanged(
        CameraSnapshot(
          centerLat: pos.target.latitude,
          centerLng: pos.target.longitude,
          zoom: pos.zoom,
        ),
      );
    }

    return ml.MapLibreMap(
      styleString: styleJson,
      initialCameraPosition: ml.CameraPosition(
        target: ml.LatLng(initialCamera.lat, initialCamera.lng),
        zoom: initialCamera.zoom,
      ),
      minMaxZoomPreference: _zoomRange,
      trackCameraPosition: true,
      compassEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      // Feature dragging is unused, and it would compete with panning.
      dragEnabled: false,
      attributionButtonPosition: ml.AttributionButtonPosition.bottomLeft,
      attributionButtonMargins: math.Point(8, attributionBottom),
      onMapCreated: (controller) {
        _controller = controller;
        final move = _pendingMove;
        _pendingMove = null;
        if (move != null) controller.moveCamera(move);
        controller.onFeatureTapped.add((point, at, id, layerId, _) {
          switch (layerId) {
            case _clusterLayer:
              _clusterCenter(controller, point, at).then(
                (c) => onTapCluster?.call(c.latitude, c.longitude),
              );
            case _pinLayer || _selectedLayer:
              final marker = _markerFor(id, at);
              if (marker != null) onTapMarker?.call(marker.id);
          }
        });
      },
      onStyleLoadedCallback: () async {
        final icons = await loadIcons();
        final controller = _controller;
        if (controller == null || controller.isDisposed) return;
        await _addLayers(controller, icons);
      },
      onCameraMove: emit,
      onCameraIdle: () {
        final pos = _controller?.cameraPosition;
        if (pos != null) emit(pos);
      },
      onMapClick: (_, __) => onTapMap?.call(),
    );
  }

  /// The tapped cluster's own centre; the tap point if it can't be read.
  Future<ml.LatLng> _clusterCenter(
    ml.MapLibreMapController controller,
    math.Point<double> point,
    ml.LatLng tapped,
  ) async {
    final hits = await controller.queryRenderedFeatures(
      point,
      const [_clusterLayer],
      null,
    );
    if (hits case [{'geometry': {'coordinates': [num lng, num lat]}}, ...]) {
      return ml.LatLng(lat.toDouble(), lng.toDouble());
    }
    return tapped;
  }

  /// Resolves a tap by feature id. Falls back to the closest marker in case a
  /// platform drops the string id of a clustered source's features.
  MapMarker? _markerFor(String id, ml.LatLng tapped) {
    final candidates = [..._markers, if (_selected != null) _selected!];
    MapMarker? closest;
    var best = double.infinity;
    for (final m in candidates) {
      if (m.id == id) return m;
      final d = distanceMeters(tapped.latitude, tapped.longitude, m.lat, m.lng);
      if (d < best) {
        best = d;
        closest = m;
      }
    }
    return closest;
  }

  Future<void> _addLayers(
    ml.MapLibreMapController c,
    Map<String, Uint8List> icons,
  ) async {
    for (final icon in icons.entries) {
      await c.addImage(icon.key, icon.value);
    }

    await c.addGeoJsonSource(_user, _userGeoJson());
    for (final source in const [_places, _numbers]) {
      await c.addSource(
        source,
        ml.GeojsonSourceProperties(
          data: _markersGeoJson(_markers),
          cluster: true,
          clusterRadius: 44,
          clusterMaxZoom: _clusterMaxZoom,
        ),
      );
    }
    await c.addGeoJsonSource(_selection, _selectionGeoJson());

    await c.addCircleLayer(
      _user,
      'hmp-user-halo',
      ml.CircleLayerProperties(
        circleRadius: 22,
        circleColor: _hex(HmpColors.userDot),
        circleOpacity: HmpColors.userDotHalo.a,
      ),
      enableInteraction: false,
    );
    await c.addCircleLayer(
      _user,
      'hmp-user-dot',
      ml.CircleLayerProperties(
        circleRadius: 7,
        circleColor: _hex(HmpColors.userDot),
        circleStrokeColor: '#ffffff',
        circleStrokeWidth: 3.5,
      ),
      enableInteraction: false,
    );

    const isCluster = ['has', 'point_count'];
    await c.addSymbolLayer(
      _places,
      _pinLayer,
      _pinProperties(1),
      filter: const ['!', isCluster],
    );
    await c.addCircleLayer(
      _places,
      _clusterLayer,
      ml.CircleLayerProperties(
        circleRadius: const [
          'step',
          ['get', 'point_count'],
          18,
          10,
          22,
          50,
          27,
        ],
        circleColor: _hex(HmpColors.plum800),
        circleStrokeColor: _hex(HmpColors.cream50),
        circleStrokeWidth: 3,
      ),
      filter: isCluster,
    );
    await c.addSymbolLayer(
      _numbers,
      'hmp-cluster-count',
      ml.SymbolLayerProperties(
        textField: const ['get', 'point_count_abbreviated'],
        textFont: const ['Noto Sans Bold'],
        textSize: 14,
        textColor: _hex(HmpColors.cream50),
        textAllowOverlap: true,
        textIgnorePlacement: true,
      ),
      filter: isCluster,
      enableInteraction: false,
    );
    await c.addSymbolLayer(
      _selection,
      _selectedLayer,
      _pinProperties(_selectedScale),
    );

    _layersReady = true;
    // Anything set while the layers were being added.
    await _pushMarkers();
    await _push(_selection, _selectionGeoJson());
    await _push(_user, _userGeoJson());
  }

  static ml.SymbolLayerProperties _pinProperties(double scale) =>
      ml.SymbolLayerProperties(
        iconImage: const ['get', 'icon'],
        iconSize: scale,
        iconAnchor: 'bottom',
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      );

  static String _hex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }

  Map<String, dynamic> _userGeoJson() {
    final user = _userLocation;
    return _collection([if (user != null) _point(user.lat, user.lng)]);
  }

  Map<String, dynamic> _selectionGeoJson() =>
      _markersGeoJson([if (_selected != null) _selected!]);

  static Map<String, dynamic> _markersGeoJson(List<MapMarker> markers) =>
      _collection([
        for (final m in markers)
          {
            ..._point(m.lat, m.lng),
            'id': m.id,
            'properties': {'icon': m.icon},
          },
      ]);

  static Map<String, dynamic> _point(double lat, double lng) => {
        'type': 'Feature',
        'properties': <String, dynamic>{},
        'geometry': {
          'type': 'Point',
          'coordinates': [lng, lat],
        },
      };

  static Map<String, dynamic> _collection(List<Map<String, dynamic>> f) =>
      {'type': 'FeatureCollection', 'features': f};

  Future<void> _push(String source, Map<String, dynamic> geoJson) async {
    final c = _controller;
    if (!_layersReady || c == null || c.isDisposed) return;
    await c.setGeoJsonSource(source, geoJson);
  }

  Future<void> _pushMarkers() async {
    final geoJson = _markersGeoJson(_markers);
    await _push(_places, geoJson);
    await _push(_numbers, geoJson);
  }

  @override
  Future<void> setMarkers(List<MapMarker> markers) {
    _markers = markers;
    return _pushMarkers();
  }

  @override
  Future<void> setSelectedMarker(MapMarker? marker) {
    _selected = marker;
    return _push(_selection, _selectionGeoJson());
  }

  @override
  Future<void> setUserLocation(LatLng? location) {
    _userLocation = location;
    return _push(_user, _userGeoJson());
  }

  @override
  Future<void> flyTo({
    required double lat,
    required double lng,
    double? zoom,
    EdgeInsets padding = EdgeInsets.zero,
    bool animate = true,
  }) async {
    final targetZoom = zoom ?? this.zoom;
    final center = cameraCenterFor(lat, lng, targetZoom, padding);
    final update = ml.CameraUpdate.newLatLngZoom(
      ml.LatLng(center.lat, center.lng),
      targetZoom,
    );
    final c = _controller;
    if (c == null) {
      _pendingMove = update;
      _lastZoom = targetZoom;
      return;
    }
    if (c.isDisposed) return;
    if (animate) {
      await c.animateCamera(update, duration: _cameraDuration);
    } else {
      await c.moveCamera(update);
    }
  }

  @override
  double get zoom => _controller?.cameraPosition?.zoom ?? _lastZoom;
}
