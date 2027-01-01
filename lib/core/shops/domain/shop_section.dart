import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

/// The two client-curated online-shop lists (006 FR-022). Each section is
/// backed by its own published Google Sheet; [values] order is display order.
enum ShopSection {
  meat,
  clothing;

  String label(AppLocalizations l10n) => switch (this) {
        ShopSection.meat => l10n.shopsSectionMeat,
        ShopSection.clothing => l10n.shopsSectionClothing,
      };

  /// SharedPreferences key holding the last good raw CSV for this section.
  String get cacheKey => 'shops_cache_${name}_csv';
}
