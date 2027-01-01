import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/location/location_service.dart';

import 'sort.dart';

/// The sort order the user chose for the list (003-map-screen FR-020).
class SortModeNotifier extends Notifier<SortMode> {
  @override
  SortMode build() => SortMode.nearest;

  void set(SortMode mode) => state = mode;
}

final sortModeProvider =
    NotifierProvider<SortModeNotifier, SortMode>(SortModeNotifier.new);

/// The order actually applied: "nearest" needs a location, so without one the
/// list is alphabetical — and says so.
final effectiveSortModeProvider = Provider<SortMode>((ref) {
  final mode = ref.watch(sortModeProvider);
  final located = ref.watch(userLatLngProvider) != null;
  return mode == SortMode.nearest && !located ? SortMode.alphabetical : mode;
});
