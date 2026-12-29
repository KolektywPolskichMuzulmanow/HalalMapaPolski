import 'dart:async';

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/location/location_service.dart';
import 'package:halal_map_polskie/core/map/map_engine.dart';
import 'package:halal_map_polskie/core/map/projection.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';

import '../pin_icons.dart';
import '../state/map_providers.dart';
import '../state/map_selection_notifier.dart';

/// The interactive map. It hands the [MapEngine] what to draw (pins, the
/// selection, the user dot) and reports what the user does with it; the screen
/// around it moves the camera.
///
/// The native surface is built once and cached: rebuilding this widget never
/// reconfigures it (003-map-screen R3).
class MapView extends ConsumerStatefulWidget {
  const MapView({
    required this.initialCamera,
    required this.styleJson,
    required this.restingPadding,
    required this.onPlaceTap,
    required this.onClusterTap,
    required this.onMapTap,
    required this.onMapDrag,
    super.key,
  });

  final CameraTarget initialCamera;
  final String styleJson;

  /// What covers the map at rest: the top controls and the slim sheet.
  final EdgeInsets restingPadding;

  final void Function(String placeId) onPlaceTap;
  final void Function(double lat, double lng) onClusterTap;
  final VoidCallback onMapTap;

  /// Called once per gesture when the user starts dragging the map.
  final VoidCallback onMapDrag;

  @override
  ConsumerState<MapView> createState() => _MapViewState();
}

class _MapViewState extends ConsumerState<MapView> {
  static const Duration _settle = Duration(milliseconds: 150);

  late CameraSnapshot _camera;
  Size _size = Size.zero;
  Timer? _settleTimer;
  Widget? _surface;
  Offset? _dragOrigin;

  MapEngine get _engine => ref.read(mapEngineProvider);

  @override
  void initState() {
    super.initState();
    _camera = CameraSnapshot(
      centerLat: widget.initialCamera.lat,
      centerLng: widget.initialCamera.lng,
      zoom: widget.initialCamera.zoom,
    );
    ref
      ..listenManual(
        categoryFilteredProvider,
        (_, places) => _engine.setMarkers([for (final p in places) _marker(p)]),
        fireImmediately: true,
      )
      ..listenManual(
        selectedPlaceProvider,
        (_, place) =>
            _engine.setSelectedMarker(place == null ? null : _marker(place)),
        fireImmediately: true,
      )
      ..listenManual(
        userLatLngProvider,
        (_, user) => _engine.setUserLocation(user),
        fireImmediately: true,
      );
  }

  @override
  void dispose() {
    _settleTimer?.cancel();
    super.dispose();
  }

  static MapMarker _marker(Place p) => MapMarker(
        id: p.id,
        lat: p.lat,
        lng: p.lng,
        icon: pinIconName(p.category),
      );

  void _onCameraChanged(CameraSnapshot camera) {
    _camera = camera;
    _scheduleBounds();
  }

  /// Publishes the visible bounds once movement stops, so the list doesn't
  /// churn during a gesture.
  void _scheduleBounds([Duration delay = _settle]) {
    _settleTimer?.cancel();
    _settleTimer = Timer(delay, () {
      if (!mounted || _size.isEmpty) return;
      ref
          .read(mapBoundsProvider.notifier)
          .set(visibleBounds(_camera, _size, widget.restingPadding));
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    final origin = _dragOrigin;
    if (origin == null || (event.position - origin).distance < kTouchSlop) {
      return;
    }
    _dragOrigin = null;
    widget.onMapDrag();
  }

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    _surface ??= _engine.buildMap(
      initialCamera: widget.initialCamera,
      styleJson: widget.styleJson,
      loadIcons: () => renderPinIcons(pixelRatio),
      onCameraChanged: _onCameraChanged,
      onTapMarker: (id) => widget.onPlaceTap(id),
      onTapCluster: (lat, lng) => widget.onClusterTap(lat, lng),
      onTapMap: () => widget.onMapTap(),
      attributionBottom: widget.restingPadding.bottom + 8,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.biggest != _size) {
          _size = constraints.biggest;
          _scheduleBounds(Duration.zero);
        }
        return Listener(
          onPointerDown: (e) => _dragOrigin = e.position,
          onPointerMove: _onPointerMove,
          child: _surface,
        );
      },
    );
  }
}
