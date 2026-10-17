import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:halal_map_polskie/core/routing/app_router.dart';
import 'package:halal_map_polskie/core/search/place_match.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../state/map_providers.dart';
import '../state/map_search_notifier.dart';
import 'list_row.dart';

/// The Lista view (design "List view"): a scrollable list of all visible places
/// on a flat cream surface, with the inline text filter applied on top of the
/// category filter + sort.
/// "Brak wyników" when the filter matches nothing.
/// (FR-015/FR-019, ANIMATIONS.md §5)
class ListViewBody extends ConsumerStatefulWidget {
  const ListViewBody({super.key});

  @override
  ConsumerState<ListViewBody> createState() => _ListViewBodyState();
}

class _ListViewBodyState extends ConsumerState<ListViewBody> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final places = ref.watch(visiblePlacesProvider);
    final query = ref.watch(mapSearchQueryProvider);
    final filtered = query.trim().isEmpty
        ? places
        : places
            .where((p) => matchesQuery(p, query, l10n))
            .toList(growable: false);

    return DecoratedBox(
      decoration: const BoxDecoration(color: HmpColors.cream50),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Top padding clears the shared search bar + toggle/sort chrome.
            const SliverPadding(padding: EdgeInsets.only(top: 96)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.mapAllPlacesTitle,
                      style: const TextStyle(
                        fontFamily: HmpFonts.ui,
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                        color: HmpColors.plum900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.mapPlacesCount(filtered.length),
                      style: const TextStyle(
                        fontFamily: HmpFonts.ui,
                        fontSize: 12,
                        color: HmpColors.plum700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      l10n.searchNoResults,
                      style: const TextStyle(
                        fontFamily: HmpFonts.ui,
                        fontSize: 15,
                        color: HmpColors.muted,
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 20,
                  endIndent: 20,
                  color: Color(0x142A2021),
                ),
                itemBuilder: (context, i) {
                  final place = filtered[i];
                  return ListRow(
                    place: place,
                    onTap: () => context.push(placeDetailLocation(place.id)),
                  );
                },
              ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        ),
      ),
    );
  }
}
