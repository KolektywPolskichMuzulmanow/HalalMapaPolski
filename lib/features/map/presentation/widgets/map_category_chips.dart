import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/places/presentation/category_style.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';
import 'package:halal_map_polskie/shared/widgets/tappable.dart';

import '../state/map_filter_notifier.dart';
import 'tall_tap_target.dart';

/// Horizontal, single-select category chip row (design "Category filter
/// chips"): "Wszystko" + a chip per category present. Chips are quick
/// shortcuts into the shared `activeCategories` set; when 2+ categories are
/// selected (via the filter sheet) no single chip is active. (FR-011)
class MapCategoryChips extends ConsumerWidget {
  const MapCategoryChips({super.key});

  /// Height of the row, which is taller than the chips so they are easy to
  /// tap.
  static double height(BuildContext context) =>
      26 + MediaQuery.textScalerOf(context).scale(18);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(availableCategoriesProvider);
    final active = ref.watch(activeCategoriesProvider);
    final single = active.length == 1 ? active.first : null;
    final notifier = ref.read(activeCategoriesProvider.notifier);

    return SizedBox(
      height: height(context),
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: [
          _Chip(
            label: l10n.chipAll,
            active: active.isEmpty,
            onTap: notifier.clear,
          ),
          for (final c in categories) ...[
            const SizedBox(width: 8),
            _Chip(
              label: c.label(l10n),
              icon: c.icon,
              iconColor: c.color,
              active: single == c,
              onTap: () => notifier.selectOnly(c),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.active,
    required this.onTap,
    this.icon,
    this.iconColor,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return TallTapTarget(
      onTap: onTap,
      child: Tappable(
        borderRadius: BorderRadius.circular(HmpRadii.pill),
        onTap: onTap,
        semanticLabel: label,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? HmpColors.plum800 : HmpColors.cream50,
            borderRadius: BorderRadius.circular(HmpRadii.pill),
            boxShadow: active ? null : HmpShadows.card,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: active ? HmpColors.cream50 : iconColor,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: HmpFonts.ui,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: active ? HmpColors.cream50 : HmpColors.plum800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
