import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../places/data/place_repository.dart';
import '../places/domain/place.dart';
import '../shops/data/shop_repository.dart';
import '../shops/domain/shop_section.dart';

/// Reads a provider — `ref.read` in widgets, `container.read` in tests.
typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

/// Starts loading places and both shop lists as soon as the app launches, so
/// Home search can find shops before E-sklepy is ever opened (006 FR-028).
///
/// Nothing is awaited — the splash must not wait on the network (NFR-001) —
/// and errors are ignored here; they surface wherever the data is watched.
void prefetchStartupData(ProviderReader read) {
  read<Future<List<Place>>>(placesProvider.future).ignore();
  for (final section in ShopSection.values) {
    read<Future<ShopListResult>>(shopListProvider(section).future).ignore();
  }
}
