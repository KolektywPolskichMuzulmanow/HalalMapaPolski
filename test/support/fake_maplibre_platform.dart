import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

typedef FakeLayer = ({String source, Map<String, dynamic> properties});

/// Stands in for the native map below `MapLibreEngine`. As on a phone, the map
/// exists only some time after its widget is built: here, once a test calls
/// [create]. Records camera moves, sources and layers.
class FakeMapLibrePlatform extends MapLibrePlatform {
  /// Makes every [MapLibreMap] built from now on use a new fake.
  static FakeMapLibrePlatform install() {
    final original = MapLibrePlatform.createInstance;
    final fake = FakeMapLibrePlatform();
    MapLibrePlatform.createInstance = () => fake;
    fake._restore = () => MapLibrePlatform.createInstance = original;
    return fake;
  }

  late final VoidCallback _restore;
  late OnPlatformViewCreatedCallback _onCreated;

  /// Camera updates as the plugin sends them, with how they were sent.
  final moves = <(String, Object?)>[];

  /// The data each source shows now, by source id.
  final data = <String, Object?>{};

  /// Layers by id.
  final layers = <String, FakeLayer>{};

  void uninstall() => _restore();

  /// The native map is ready to use.
  void create() => _onCreated(0);

  /// The style has loaded, so sources and layers can be added.
  void loadStyle() => onMapStyleLoadedPlatform(null);

  @override
  Widget buildView(
    Map<String, dynamic> creationParams,
    OnPlatformViewCreatedCallback onPlatformViewCreated,
    Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers,
  ) {
    _onCreated = onPlatformViewCreated;
    return const SizedBox.expand();
  }

  @override
  Future<void> initPlatform(int id) async {}

  @override
  Future<bool?> animateCamera(
    CameraUpdate cameraUpdate, {
    Duration? duration,
  }) async {
    moves.add(('animate', cameraUpdate.toJson()));
    return true;
  }

  @override
  Future<bool?> moveCamera(CameraUpdate cameraUpdate) async {
    moves.add(('jump', cameraUpdate.toJson()));
    return true;
  }

  @override
  Future<void> addSource(String sourceId, SourceProperties properties) async =>
      data[sourceId] = properties.toJson()['data'];

  @override
  Future<void> addGeoJsonSource(
    String sourceId,
    Map<String, dynamic> geojson, {
    String? promoteId,
  }) async =>
      data[sourceId] = geojson;

  @override
  Future<void> setGeoJsonSource(
    String sourceId,
    Map<String, dynamic> geojson,
  ) async =>
      data[sourceId] = geojson;

  @override
  Future<void> addSymbolLayer(
    String sourceId,
    String layerId,
    Map<String, dynamic> properties, {
    String? belowLayerId,
    String? sourceLayer,
    double? minzoom,
    double? maxzoom,
    dynamic filter,
    required bool enableInteraction,
  }) async =>
      layers[layerId] = (source: sourceId, properties: properties);

  @override
  Future<void> addCircleLayer(
    String sourceId,
    String layerId,
    Map<String, dynamic> properties, {
    String? belowLayerId,
    String? sourceLayer,
    double? minzoom,
    double? maxzoom,
    dynamic filter,
    required bool enableInteraction,
  }) async =>
      layers[layerId] = (source: sourceId, properties: properties);

  /// Everything else the plugin calls needs no answer here.
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
