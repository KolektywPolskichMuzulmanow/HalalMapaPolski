import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/links/open_external_link.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';

/// The map credits: MapTiler's logo and the two copyright links its terms ask
/// for on every map (007 FR-008). They replace the map's own (i) button, which
/// hides the text until it is tapped.
///
/// The logo is https://api.maptiler.com/resources/logo.svg, drawn for a dark
/// background, so the pill is dark. It is as small and see-through as it can
/// be while the text still has 4.5:1 contrast on the map's base colour.
class MapAttribution extends ConsumerWidget {
  const MapAttribution({super.key});

  /// Space above and below the pill that still belongs to the links, so they
  /// are easy to tap while the pill covers little of the map.
  static const double _tapMargin = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget link(String url, Widget child) => Semantics(
          link: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => openExternalLink(context, ref, url),
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(minHeight: HmpSpacing.minTapTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Center(widthFactor: 1, heightFactor: 1, child: child),
              ),
            ),
          ),
        );

    return DefaultTextStyle.merge(
      style: const TextStyle(
        fontFamily: HmpFonts.ui,
        fontSize: 8,
        color: HmpColors.cream50,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            top: _tapMargin,
            bottom: _tapMargin,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: HmpColors.plum900.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(HmpRadii.iconSm),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Wrap(
              textDirection: TextDirection.ltr,
              children: [
                link(
                  'https://www.maptiler.com/',
                  Image.asset(
                    'assets/maptiler.png',
                    width: 40,
                    height: 12,
                    semanticLabel: 'MapTiler',
                  ),
                ),
                link(
                  'https://www.maptiler.com/copyright/',
                  const Text('© MapTiler', textDirection: TextDirection.ltr),
                ),
                link(
                  'https://www.openstreetmap.org/copyright',
                  const Text(
                    '© OpenStreetMap contributors',
                    textDirection: TextDirection.ltr,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
