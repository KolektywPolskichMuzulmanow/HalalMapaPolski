import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../state/map_filter_notifier.dart';

/// The search pill over the map: tapping it opens the search overlay, and the
/// button inside opens the category filters. The button fills in while a
/// filter is on (007 FR-020/FR-021).
class MapSearchBar extends ConsumerWidget {
  const MapSearchBar({
    required this.onOpenSearch,
    required this.onOpenFilter,
    super.key,
  });

  static const double height = 52;

  final VoidCallback onOpenSearch;
  final VoidCallback onOpenFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filtered = ref.watch(activeCategoriesProvider).isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(HmpRadii.search),
        boxShadow: HmpShadows.card,
      ),
      child: Material(
        color: HmpColors.cream50,
        borderRadius: BorderRadius.circular(HmpRadii.search),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  child: InkWell(
                    onTap: onOpenSearch,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: HmpColors.plum800),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.mapSearchHint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: HmpFonts.ui,
                                fontSize: 16,
                                color: HmpColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onOpenFilter,
                tooltip:
                    filtered ? l10n.mapFiltersActive : l10n.mapFiltersTitle,
                isSelected: filtered,
                style: IconButton.styleFrom(
                  foregroundColor:
                      filtered ? HmpColors.cream50 : HmpColors.plum800,
                  backgroundColor: filtered ? HmpColors.plum800 : null,
                ),
                icon: const Icon(Icons.tune),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
