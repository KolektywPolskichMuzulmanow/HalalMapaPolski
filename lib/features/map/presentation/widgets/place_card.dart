import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:halal_map_polskie/core/location/distance.dart';
import 'package:halal_map_polskie/core/maps/maps_launcher.dart';
import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';
import 'package:halal_map_polskie/core/places/presentation/category_style.dart';
import 'package:halal_map_polskie/core/routing/app_router.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/features/home/presentation/state/bookmarks_notifier.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../state/map_providers.dart';
import 'category_tile.dart';
import 'sheet_surface.dart';

/// The selected place (007 FR-015–FR-017). It replaces the list sheet while a
/// place is selected; swiping it down closes it. Shows only what the data has:
/// no rating, hours or address (003-map-screen FR-013).
class PlaceCard extends StatelessWidget {
  const PlaceCard({required this.place, required this.onClose, super.key});

  final Place place;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final comment = place.comment;
    return GestureDetector(
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) > 200) onClose();
      },
      child: SheetSurface(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetHandle(),
              _Title(place: place, onClose: onClose),
              if (comment != null && comment.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  comment,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: HmpFonts.ui,
                    fontSize: 14,
                    height: 1.35,
                    color: HmpColors.plum700,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _Actions(place: place),
            ],
          ),
        ),
      ),
    );
  }
}

class _Title extends ConsumerWidget {
  const _Title({required this.place, required this.onClose});

  final Place place;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final meters = ref.watch(distanceMetersForProvider(place));
    final hasPrayerTimes = place.category == Category.masjid &&
        (place.mawaqitLink?.isNotEmpty ?? false);
    final meta = [
      place.category.label(l10n),
      if (meters != null)
        formatDistance(meters, Localizations.localeOf(context).toString()),
      if (hasPrayerTimes) l10n.mapPrayerTimes,
    ].join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CategoryTile(category: place.category, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                place.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: HmpFonts.ui,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  height: 1.2,
                  color: HmpColors.plum900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                meta,
                style: const TextStyle(
                  fontFamily: HmpFonts.ui,
                  fontSize: 13,
                  color: HmpColors.muted,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onClose,
          tooltip: l10n.mapCloseCard,
          icon: const Icon(Icons.close, color: HmpColors.plum800),
        ),
      ],
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.place});

  final Place place;

  static const _label = TextStyle(
    fontFamily: HmpFonts.ui,
    fontFamilyFallback: [HmpFonts.arabic],
    fontWeight: FontWeight.w700,
    fontSize: 14,
  );
  static const _minimum = Size(0, 48);
  static final _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(HmpRadii.button),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved =
        ref.watch(bookmarksProvider.select((ids) => ids.contains(place.id)));
    final secondary = OutlinedButton.styleFrom(
      minimumSize: _minimum,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      foregroundColor: HmpColors.plum800,
      side: const BorderSide(color: HmpColors.sand400),
      shape: _shape,
      textStyle: _label,
    );

    // Wraps onto a second line at large text sizes instead of overflowing.
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: () => ref.read(mapsLauncherProvider).openPlace(place),
          style: FilledButton.styleFrom(
            minimumSize: _minimum,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            backgroundColor: HmpColors.plum800,
            foregroundColor: HmpColors.cream50,
            shape: _shape,
            textStyle: _label,
          ),
          icon: const Icon(Icons.directions, size: 20),
          label: Text(l10n.mapNavigate),
        ),
        OutlinedButton.icon(
          onPressed: () {
            HapticFeedback.lightImpact();
            ref.read(bookmarksProvider.notifier).toggle(place.id);
          },
          style: secondary,
          icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border, size: 20),
          label: Text(saved ? l10n.mapSaved : l10n.mapSave),
        ),
        OutlinedButton(
          onPressed: () => context.push(placeDetailLocation(place.id)),
          style: secondary,
          child: Text(l10n.mapDetails),
        ),
      ],
    );
  }
}
