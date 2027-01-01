import 'package:flutter/material.dart';

import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';
import 'package:halal_map_polskie/shared/widgets/skeleton_pulse.dart';
import 'place_card.dart';

/// Pulsing placeholders for the Featured row while data loads (FR-023 —
/// skeletons, not spinners; 006 FR-018 shared SkeletonPulse).
class FeaturedSkeletonRow extends StatelessWidget {
  const FeaturedSkeletonRow({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 116 + 12 + 22, // image + body padding + name line, approx
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: HmpSpacing.screenH,
        ),
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => SkeletonPulse(
          child: Container(
            width: PlaceCard.width,
            height: 150,
            decoration: BoxDecoration(
              color: HmpColors.sand200,
              borderRadius: BorderRadius.circular(HmpRadii.cardCompact),
            ),
          ),
        ),
      ),
    );
  }
}

/// Friendly empty-state message shown when a category filter yields no places
/// (FR-023).
class HomeEmptyCategory extends StatelessWidget {
  const HomeEmptyCategory({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        HmpSpacing.screenH,
        16,
        HmpSpacing.screenH,
        16,
      ),
      child: Text(
        l10n.homeEmptyCategory,
        style: const TextStyle(
          fontFamily: HmpFonts.ui,
          fontSize: HmpType.meta,
          color: HmpColors.muted,
        ),
      ),
    );
  }
}
