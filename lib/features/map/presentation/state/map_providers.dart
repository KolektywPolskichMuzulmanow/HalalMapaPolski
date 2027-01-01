import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/location/distance.dart';
import 'package:halal_map_polskie/core/location/location_service.dart';
import 'package:halal_map_polskie/core/map/map_config.dart';
import 'package:halal_map_polskie/core/map/projection.dart';
import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';

import 'map_filter_notifier.dart';
import 'sort.dart';
import 'sort_notifier.dart';

/// Resolved custom style JSON (with the MapTiler key injected), keyed by
/// brightness. Overridden in widget tests to avoid asset loading.
final mapStyleProvider = FutureProvider.family<String, bool>(
  (ref, isDark) => MapConfig.loadStyle(isDark: isDark),
);

/// Places shown on the map: all loaded places intersected with the active
/// category filter (empty filter = all). Empty while loading/error.
/// (003-map-screen FR-011)
final categoryFilteredProvider = Provider<List<Place>>((ref) {
  final places = ref.watch(placesProvider).value ?? const <Place>[];
  final active = ref.watch(activeCategoriesProvider);
  if (active.isEmpty) return places;
  return places
      .where((Place p) => active.contains(p.category))
      .toList(growable: false);
});

/// The filtered places in the chosen order.
final visiblePlacesProvider = Provider<List<Place>>((ref) {
  final places = [...ref.watch(categoryFilteredProvider)];
  final user = ref.watch(userLatLngProvider);
  final mode = ref.watch(effectiveSortModeProvider);
  places.sort(comparatorFor(mode, user: user));
  return places;
});

/// The part of the map on screen, updated by `MapView` whenever the camera
/// settles. Null until the map has been laid out.
class MapBounds extends Notifier<GeoBounds?> {
  @override
  GeoBounds? build() => null;
  void set(GeoBounds bounds) => state = bounds;
}

final mapBoundsProvider =
    NotifierProvider<MapBounds, GeoBounds?>(MapBounds.new);

/// The sheet's list: places on screen, then the rest, each in the chosen order
/// (007 FR-012). Everything counts as on screen until the map is laid out.
final mapListProvider =
    Provider<({List<Place> inView, List<Place> others})>((ref) {
  final places = ref.watch(visiblePlacesProvider);
  final bounds = ref.watch(mapBoundsProvider);
  if (bounds == null) return (inView: places, others: const []);
  final inView = <Place>[];
  final others = <Place>[];
  for (final p in places) {
    (bounds.contains(p.lat, p.lng) ? inView : others).add(p);
  }
  return (inView: inView, others: others);
});

/// Distance in metres from the user to [place], or null when no location
/// (003-map-screen FR-009). The widget layer formats it locale-aware.
final distanceMetersForProvider = Provider.family<double?, Place>((ref, place) {
  final user = ref.watch(userLatLngProvider);
  if (user == null) return null;
  return distanceMeters(user.lat, user.lng, place.lat, place.lng);
});
