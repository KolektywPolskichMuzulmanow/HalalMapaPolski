import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';

/// WCAG 2.1 relative luminance of an opaque colour.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// [fg] at [alpha] composited over [bg] (the pill-tint backgrounds).
Color _tint(Color fg, double alpha, Color bg) => Color.from(
      alpha: 1,
      red: fg.r * alpha + bg.r * (1 - alpha),
      green: fg.g * alpha + bg.g * (1 - alpha),
      blue: fg.b * alpha + bg.b * (1 - alpha),
    );

void main() {
  group('HmpColors (client palette, 006 research R7)', () {
    test('brand values match the sampled client palette', () {
      expect(HmpColors.plum950, const Color(0xFF2A2021));
      expect(HmpColors.plum800, const Color(0xFF4A3335));
      expect(HmpColors.sand300, const Color(0xFFF4DCBC));
      expect(HmpColors.cream50, const Color(0xFFFDF8F1));
    });

    test('category tints are unchanged', () {
      expect(HmpColors.catRest, const Color(0xFF8A4A36));
      expect(HmpColors.catMosque, const Color(0xFF3F6B5A));
      expect(HmpColors.catGroc, const Color(0xFFB07A2A));
      expect(HmpColors.catShop, const Color(0xFF5B4A8A));
      expect(HmpColors.catCem, const Color(0xFF5A6473));
    });
  });

  group('WCAG AA contrast (FR-016, SC-6)', () {
    const bodyText = 4.5;
    const largeOrUi = 3.0;
    final pairs = <(String, Color, Color, double)>[
      ('plum900 on cream50', HmpColors.plum900, HmpColors.cream50, bodyText),
      ('plum800 on cream50', HmpColors.plum800, HmpColors.cream50, bodyText),
      ('plum700 on cream50', HmpColors.plum700, HmpColors.cream50, bodyText),
      ('muted on cream50', HmpColors.muted, HmpColors.cream50, bodyText),
      ('mauve600 on cream50', HmpColors.mauve600, HmpColors.cream50, bodyText),
      ('mauve500 on cream50', HmpColors.mauve500, HmpColors.cream50, largeOrUi),
      ('plum800 on cream100', HmpColors.plum800, HmpColors.cream100, bodyText),
      ('muted on cream100', HmpColors.muted, HmpColors.cream100, bodyText),
      ('plum800 on sand300', HmpColors.plum800, HmpColors.sand300, bodyText),
      ('plum800 on sand200', HmpColors.plum800, HmpColors.sand200, bodyText),
      ('muted on sand200', HmpColors.muted, HmpColors.sand200, bodyText),
      ('cream50 on plum800', HmpColors.cream50, HmpColors.plum800, bodyText),
      ('sand300 on plum800', HmpColors.sand300, HmpColors.plum800, bodyText),
      ('sand300 on plum950', HmpColors.sand300, HmpColors.plum950, bodyText),
      ('closed on cream50', HmpColors.closed, HmpColors.cream50, bodyText),
      ('warn on cream50', HmpColors.warn, HmpColors.cream50, largeOrUi),
      for (final (name, c) in [
        ('catRest', HmpColors.catRest),
        ('catMosque', HmpColors.catMosque),
        ('catGroc', HmpColors.catGroc),
        ('catShop', HmpColors.catShop),
        ('catCem', HmpColors.catCem),
      ]) ...[
        ('$name on cream50', c, HmpColors.cream50, largeOrUi),
        ('white on $name', Colors.white, c, largeOrUi),
      ],
      (
        'verify on its 14% pill tint',
        HmpColors.verify,
        _tint(HmpColors.verify, 0.14, HmpColors.cream50),
        bodyText,
      ),
      (
        'pending on its 14% pill tint',
        HmpColors.pending,
        _tint(HmpColors.pending, 0.14, HmpColors.cream50),
        bodyText,
      ),
    ];

    for (final (name, fg, bg, minimum) in pairs) {
      test('$name ≥ $minimum:1', () {
        expect(_contrast(fg, bg), greaterThanOrEqualTo(minimum));
      });
    }
  });

  group('HmpFonts', () {
    test('one Latin family and one Arabic family', () {
      expect(HmpFonts.ui, 'TeXGyreHeros');
      expect(HmpFonts.arabic, 'NotoSansArabic');
    });
  });

  group('HmpRadii', () {
    test('card radius matches design system', () {
      expect(HmpRadii.card, 22.0);
    });

    test('pill radius matches design system', () {
      expect(HmpRadii.pill, 999.0);
    });
  });
}
