import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../state/shop_section_notifier.dart';

/// Mięso halal / Odzież switch at the top of E-sklepy (006 FR-022).
class ShopSectionSwitcher extends ConsumerWidget {
  const ShopSectionSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(shopSectionProvider);
    return SegmentedButton<ShopSection>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      segments: [
        for (final section in ShopSection.values)
          ButtonSegment(value: section, label: Text(section.label(l10n))),
      ],
      selected: {selected},
      onSelectionChanged: (sections) =>
          ref.read(shopSectionProvider.notifier).select(sections.first),
    );
  }
}
