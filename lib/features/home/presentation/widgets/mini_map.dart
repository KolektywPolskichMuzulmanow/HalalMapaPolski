import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/core/places/presentation/category_style.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import 'mini_map_painter.dart';

/// Preview of the real map: synthetic basemap, category pins, a place-count
/// pill and an "Otwórz mapę" button. Static (006 FR-017: no ambient drift,
/// float, pulse or sheen). Tapping anywhere (or the button) calls [onOpenMap].
class MiniMap extends StatelessWidget {
  const MiniMap({super.key, required this.placeCount, required this.onOpenMap});

  final int placeCount;
  final VoidCallback onOpenMap;

  static const double height = 196;

  // Decorative pins: (category, x-fraction, y-fraction).
  static const _pins = <(Category, double, double)>[
    (Category.masjid, 0.30, 0.34),
    (Category.restaurant, 0.66, 0.28),
    (Category.shop, 0.50, 0.62),
    (Category.cemetery, 0.80, 0.58),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: HmpSpacing.screenH,
      ),
      child: GestureDetector(
        onTap: onOpenMap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const CustomPaint(painter: MiniMapPainter()),
                for (final (category, fx, fy) in _pins)
                  Align(
                    alignment: FractionalOffset(fx, fy),
                    child: _Pin(category: category),
                  ),
                PositionedDirectional(
                  start: 12,
                  end: 12,
                  bottom: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Pill(
                        color: HmpColors.plum900,
                        child: Text(
                          l10n.miniMapCount(placeCount),
                          style: const TextStyle(
                            fontFamily: HmpFonts.ui,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            color: HmpColors.cream50,
                          ),
                        ),
                      ),
                      _Pill(
                        color: HmpColors.cream50,
                        onTap: onOpenMap,
                        child: Text(
                          '${l10n.miniMapOpen} ›',
                          style: const TextStyle(
                            fontFamily: HmpFonts.ui,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: HmpColors.plum900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.child, this.onTap});
  final Color color;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pill = DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(HmpRadii.button),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: child,
      ),
    );
    if (onTap == null) return pill;
    return Semantics(
      button: true,
      child: GestureDetector(onTap: onTap, child: pill),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.category});
  final Category category;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: category.name,
      child: Transform.rotate(
        angle: -math.pi / 4,
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: category.color,
            border: Border.all(color: HmpColors.cream50, width: 2.5),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(13),
              topRight: Radius.circular(13),
              bottomRight: Radius.circular(13),
              bottomLeft: Radius.circular(4),
            ),
          ),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Center(
              child: Text(category.glyph, style: const TextStyle(fontSize: 11)),
            ),
          ),
        ),
      ),
    );
  }
}
