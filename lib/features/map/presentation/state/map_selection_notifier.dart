import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';

/// The id of the place whose card is open and whose pin is enlarged; null when
/// nothing is selected (007 FR-005/FR-015).
class SelectedPlaceId extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedPlaceIdProvider =
    NotifierProvider<SelectedPlaceId, String?>(SelectedPlaceId.new);

/// The selected place, or null when nothing (or a vanished place) is selected.
final selectedPlaceProvider = Provider<Place?>((ref) {
  final id = ref.watch(selectedPlaceIdProvider);
  if (id == null) return null;
  final places = ref.watch(placesProvider).value ?? const <Place>[];
  for (final p in places) {
    if (p.id == id) return p;
  }
  return null;
});
