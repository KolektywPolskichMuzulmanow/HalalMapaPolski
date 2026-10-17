import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:halal_map_polskie/core/routing/scaffold_with_tabs.dart';
import 'package:halal_map_polskie/core/theme/theme.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../../support/app_fonts.dart';

/// The real tab shell with five empty branches.
Widget _shell(Locale locale) {
  final router = GoRouter(
    initialLocation: '/a',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => ScaffoldWithTabs(navigationShell: shell),
        branches: [
          for (final path in ['/a', '/b', '/c', '/d', '/e'])
            StatefulShellBranch(
              routes: [
                GoRoute(path: path, builder: (_, __) => const SizedBox()),
              ],
            ),
        ],
      ),
    ],
  );
  return MaterialApp.router(
    theme: AppTheme.light,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  );
}

void main() {
  setUpAll(loadAppFonts);

  const expected = {
    'pl': ['Strona', 'Mapa', 'E-sklepy', 'Zapisane', 'Profil'],
    'en': ['Home', 'Map', 'E-shops', 'Saved', 'Profile'],
    'ar': [
      'الرئيسية',
      'الخريطة',
      'متاجر إلكترونية',
      'المحفوظات',
      'الملف الشخصي',
    ],
  };

  for (final MapEntry(key: code, value: labels) in expected.entries) {
    testWidgets(
        '$code: five tabs in order, none truncated at 360 dp '
        '(FR-020, NFR-004, TC-8)', (tester) async {
      tester.view
        ..physicalSize = const Size(1080, 1920)
        ..devicePixelRatio = 3; // 360 × 640 logical
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_shell(Locale(code)));
      await tester.pumpAndSettle();

      final destinations = tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((d) => d.label)
          .toList();
      expect(destinations, hasLength(5));

      for (var i = 0; i < 5; i++) {
        // Match the label text itself — icons also render as RichText.
        final label = find.descendant(
          of: find.byType(NavigationDestination).at(i),
          matching: find.text(destinations[i]),
        );
        final paragraph = tester.renderObject<RenderParagraph>(label.first);
        final needed = paragraph.getMaxIntrinsicWidth(double.infinity);
        expect(
          needed,
          lessThanOrEqualTo(paragraph.size.width + 0.5),
          reason: '"${destinations[i]}" needs ${needed.toStringAsFixed(1)} px '
              'but has ${paragraph.size.width.toStringAsFixed(1)} px',
        );
      }
      expect(destinations, labels);
    });
  }
}
