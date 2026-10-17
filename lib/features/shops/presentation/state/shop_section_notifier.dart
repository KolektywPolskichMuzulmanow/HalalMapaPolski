import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';

/// The E-sklepy section the user is looking at. Starts on Mięso halal each
/// session and is not persisted (006 FR-022); the tab shell keeps it alive
/// while the user moves between tabs.
class ShopSectionNotifier extends Notifier<ShopSection> {
  @override
  ShopSection build() => ShopSection.meat;

  void select(ShopSection section) => state = section;
}

final shopSectionProvider =
    NotifierProvider<ShopSectionNotifier, ShopSection>(ShopSectionNotifier.new);
