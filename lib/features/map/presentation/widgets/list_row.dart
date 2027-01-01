import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/location/distance.dart';
import 'package:halal_map_polskie/core/maps/maps_launcher.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';
import 'package:halal_map_polskie/core/places/presentation/category_style.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';
import 'package:halal_map_polskie/shared/widgets/tappable.dart';

import '../state/map_providers.dart';
import 'category_tile.dart';

/// One place in the map's list: category icon, name, "category · comment",
/// the distance when located, and a Navigate button. No open/closed status or
/// address, because the data has none (003-map-screen FR-013).
class ListRow extends ConsumerWidget {
  const ListRow({required this.place, required this.onTap, super.key});

  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final meters = ref.watch(distanceMetersForProvider(place));
    final comment = place.comment;
    final meta = [
      place.category.label(l10n),
      if (comment != null && comment.isNotEmpty) comment,
    ].join(' · ');

    return Tappable(
      onTap: onTap,
      semanticLabel: place.name,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 8, 10),
        child: Row(
          children: [
            CategoryTile(category: place.category),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: HmpFonts.ui,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: HmpColors.plum900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: HmpFonts.ui,
                      fontSize: 13,
                      color: HmpColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (meters != null) ...[
              const SizedBox(width: 10),
              Text(
                formatDistance(
                  meters,
                  Localizations.localeOf(context).toString(),
                ),
                style: const TextStyle(
                  fontFamily: HmpFonts.ui,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: HmpColors.plum800,
                ),
              ),
            ],
            IconButton(
              onPressed: () => ref.read(mapsLauncherProvider).openPlace(place),
              tooltip: l10n.mapNavigate,
              icon: const Icon(Icons.directions, color: HmpColors.plum800),
            ),
          ],
        ),
      ),
    );
  }
}
