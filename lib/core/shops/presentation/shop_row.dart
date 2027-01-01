import 'package:flutter/material.dart';

import 'package:halal_map_polskie/core/shops/domain/shop.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

/// One online shop: name, the client's comment and the site the link opens.
/// Used by E-sklepy and by Home search results (006 FR-024, FR-032), so it
/// lives in core rather than in either feature.
class ShopRow extends StatelessWidget {
  const ShopRow({
    required this.shop,
    required this.onTap,
    this.showSectionLabel = false,
    this.padding = const EdgeInsetsDirectional.symmetric(
      horizontal: HmpSpacing.screenH,
      vertical: 12,
    ),
    super.key,
  });

  final Shop shop;
  final VoidCallback onTap;

  /// Shows the section (Mięso halal / Odzież) — used in search results.
  final bool showSectionLabel;

  /// Inner padding; search results pass a vertical-only padding because the
  /// result list is already padded.
  final EdgeInsetsGeometry padding;

  static const minHeight = 56.0;

  // Shop names, comments and links come from the client's sheet in their own
  // script. Unicode isolates keep each run's direction intact inside the
  // mirrored Arabic layout (FR-035): first-strong for text, LTR for the host.
  static String _isolate(String s) => '\u2068$s\u2069';
  static String _ltr(String s) => '\u2066$s\u2069';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final comment = shop.comment;
    return Semantics(
      button: true,
      label: comment == null ? shop.name : '${shop.name}. $comment',
      hint: l10n.opensOutsideApp,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: padding,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showSectionLabel) ...[
                          _SectionChip(label: shop.section.label(l10n)),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          _isolate(shop.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: HmpType.body,
                            fontWeight: FontWeight.w700,
                            color: HmpColors.plum900,
                          ),
                        ),
                        if (comment != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            _isolate(comment),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: HmpType.meta,
                              height: 1.3,
                              color: HmpColors.plum700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          _ltr(shop.displayHost),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: HmpType.tiny,
                            color: HmpColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.open_in_new,
                    size: 18,
                    color: HmpColors.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionChip extends StatelessWidget {
  const _SectionChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: HmpColors.sand300,
        borderRadius: BorderRadius.circular(HmpRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: HmpColors.plum800,
          ),
        ),
      ),
    );
  }
}
