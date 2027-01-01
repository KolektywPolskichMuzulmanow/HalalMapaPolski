import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/env/env.dart';
import 'package:halal_map_polskie/core/links/open_external_link.dart';
import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';
import 'package:halal_map_polskie/core/shops/presentation/shop_row.dart';
import 'package:halal_map_polskie/core/shops/presentation/shop_row_skeleton.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import 'state/shop_section_notifier.dart';
import 'widgets/shop_section_switcher.dart';

/// E-sklepy tab: the client's curated online shops for halal meat and Muslim
/// clothing (006 US2). Rows open the shop's own site outside the app.
/// See contracts/shops_ui_and_search.md.
class ShopsScreen extends ConsumerWidget {
  const ShopsScreen({super.key});

  static const skeletonRows = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final section = ref.watch(shopSectionProvider);
    return Scaffold(
      backgroundColor: HmpColors.cream50,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                HmpSpacing.screenH,
                16,
                HmpSpacing.screenH,
                12,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.shopsTitle,
                  style: const TextStyle(
                    fontSize: HmpType.h2,
                    fontWeight: FontWeight.w700,
                    color: HmpColors.plum900,
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: HmpSpacing.screenH),
              child: ShopSectionSwitcher(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                color: HmpColors.plum800,
                onRefresh: () => _refreshBothSections(context, ref),
                child: _SectionBody(section: section),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                HmpSpacing.screenH,
                8,
                HmpSpacing.screenH,
                12,
              ),
              child: OutlinedButton.icon(
                onPressed: () =>
                    openExternalLink(context, ref, Env.suggestFormUrl),
                icon: const Icon(Icons.add_business_outlined),
                label: Text(l10n.shopsSuggest),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: HmpColors.plum800,
                  side: const BorderSide(color: HmpColors.sand400),
                  // A button's textStyle replaces the theme's, so the family
                  // must be restated here.
                  textStyle: const TextStyle(
                    fontFamily: HmpFonts.ui,
                    fontFamilyFallback: [HmpFonts.arabic],
                    fontSize: HmpType.meta,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Pull-to-refresh reloads both sheets. If either could not be refreshed
  /// (offline, sheet unreachable) the current lists stay and the user is told
  /// (FR-029 / edge case "refresh fails while lists are shown").
  Future<void> _refreshBothSections(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).shopsRefreshFailed;
    final results = await Future.wait([
      for (final section in ShopSection.values)
        ref
            .refresh(shopListProvider(section).future)
            .then((r) => !r.isStale, onError: (Object _) => false),
    ]);
    if (results.contains(false) && context.mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(message), backgroundColor: HmpColors.plum800),
      );
    }
  }
}

/// Loading / empty / error / list for the selected section. Every state is
/// scrollable so pull-to-refresh always works.
class _SectionBody extends ConsumerWidget {
  const _SectionBody({required this.section});

  final ShopSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(shopListProvider(section));
    const physics = AlwaysScrollableScrollPhysics();
    final shops = async.value?.shops;

    if (shops == null) {
      if (async.hasError) {
        return ListView(
          physics: physics,
          padding: const EdgeInsets.all(HmpSpacing.screenH),
          children: [
            const SizedBox(height: 48),
            const Icon(Icons.cloud_off, size: 32, color: HmpColors.muted),
            const SizedBox(height: 12),
            Text(
              l10n.shopsLoadError,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: HmpType.meta,
                color: HmpColors.plum700,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => ref.invalidate(shopListProvider(section)),
                style: TextButton.styleFrom(
                  foregroundColor: HmpColors.plum800,
                ),
                child: Text(l10n.homeRetry),
              ),
            ),
          ],
        );
      }
      return ListView(
        physics: physics,
        children: [
          for (var i = 0; i < ShopsScreen.skeletonRows; i++)
            const ShopRowSkeleton(),
        ],
      );
    }

    if (shops.isEmpty) {
      return ListView(
        physics: physics,
        padding: const EdgeInsets.all(HmpSpacing.screenH),
        children: [
          const SizedBox(height: 48),
          Text(
            l10n.shopsEmpty,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: HmpType.meta,
              color: HmpColors.plum700,
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: physics,
      itemCount: shops.length,
      separatorBuilder: (_, __) => const Divider(
        height: 1,
        thickness: 1,
        indent: HmpSpacing.screenH,
        endIndent: HmpSpacing.screenH,
        color: HmpColors.sand400,
      ),
      itemBuilder: (context, i) => ShopRow(
        shop: shops[i],
        onTap: () => openExternalUri(context, ref, shops[i].uri),
      ),
    );
  }
}
