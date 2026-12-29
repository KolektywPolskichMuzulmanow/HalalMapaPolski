import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/location/location_service.dart';
import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/core/search/recent_searches.dart';
import 'package:halal_map_polskie/features/map/map_screen.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_filter_notifier.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/locate_me_fab.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/map_category_chips.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/map_search_overlay.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/place_card.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/sort_pill.dart';

import '../../../support/fake_map_engine.dart';
import '../../../support/map_harness.dart';

void main() {
  testWidgets('chips filter by one category; Wszystko clears it',
      (tester) async {
    final h = await MapHarness.pump(tester);
    Finder chip(String t) => find.descendant(
          of: find.byType(MapCategoryChips),
          matching: find.text(t),
        );

    await tester.ensureVisible(chip('Meczety'));
    await tester.pumpAndSettle();
    await tester.tap(chip('Meczety'));
    await tester.pumpAndSettle();
    expect(h.container.read(activeCategoriesProvider), {Category.masjid});

    await tester.drag(find.byType(MapCategoryChips), const Offset(400, 0));
    await tester.pumpAndSettle();
    await tester.tap(chip('Wszystko'));
    await tester.pumpAndSettle();
    expect(h.container.read(activeCategoriesProvider), isEmpty);
  });

  testWidgets(
      'the filter button opens the filters and shows when one is on '
      '(FR-021)', (tester) async {
    final h = await MapHarness.pump(tester);
    await tester.tap(find.byTooltip('Filtry'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Restauracje'));
    await tester.pumpAndSettle();

    expect(h.container.read(activeCategoriesProvider), {Category.restaurant});
    expect(
      find.byTooltip('Filtry, aktywne', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets(
      'chips and the sort button are at least 44 px tall to tap '
      '(NFR-004)', (tester) async {
    final h = await MapHarness.pump(tester);
    final chip = tester.getCenter(
      find.descendant(
        of: find.byType(MapCategoryChips),
        matching: find.text('Restauracje'),
      ),
    );
    await tester.tapAt(chip + const Offset(0, 21));
    await tester.pumpAndSettle();
    expect(h.container.read(activeCategoriesProvider), {Category.restaurant});

    await tester.tapAt(
      tester.getCenter(find.byType(SortPill)) + const Offset(0, 21),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wg kategorii'), findsOneWidget);
  });

  testWidgets('there is no Mapa/Lista switch any more (FR-020)',
      (tester) async {
    await MapHarness.pump(tester);
    expect(find.text('Lista'), findsNothing);
  });

  testWidgets(
      'search ignores accents and the filter; a filtered-out result '
      'clears the filter and opens its card (003 FR-017)', (tester) async {
    final h = await MapHarness.pump(tester);
    h.container
        .read(activeCategoriesProvider.notifier)
        .selectOnly(Category.masjid);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Szukaj na mapie…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'KARIM');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bistro Karim').last);
    await tester.pumpAndSettle();

    expect(find.byType(MapSearchOverlay), findsNothing);
    expect(h.container.read(activeCategoriesProvider), isEmpty);
    expect(find.byType(PlaceCard), findsOneWidget);
    expect(h.engine.flyToCalls.single.zoom, 15);
    expect(h.container.read(recentSearchesProvider), ['KARIM']);
  });

  testWidgets('system back closes the search', (tester) async {
    await MapHarness.pump(tester);
    await tester.tap(find.text('Szukaj na mapie…'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MapSearchOverlay), findsNothing);
  });

  testWidgets('locate-me centres on the user above the sheet', (tester) async {
    final h = await MapHarness.pump(tester, location: (lat: 52.23, lng: 21.01));
    h.engine.flyToCalls.clear();
    await tester.tap(find.byType(LocateMeFab));
    await tester.pump();
    final call = h.engine.flyToCalls.single;
    expect((call.lat, call.lng, call.zoom), (52.23, 21.01, 15));
    expect(call.padding.bottom, 64);
  });

  testWidgets('locate-me without a location does nothing', (tester) async {
    final h = await MapHarness.pump(tester);
    await tester.tap(find.byType(LocateMeFab));
    await tester.pumpAndSettle();
    expect(h.engine.flyToCalls, isEmpty);
  });

  testWidgets('locate-me goes to a location that only its tap made known',
      (tester) async {
    final h = await MapHarness.pump(tester);
    h.location.result = (lat: 50.06, lng: 19.94);
    await tester.tap(find.byType(LocateMeFab));
    await tester.pumpAndSettle();
    final call = h.engine.flyToCalls.single;
    expect((call.lat, call.lng, call.zoom), (50.06, 19.94, 15));
  });

  testWidgets('it does so after the map has been moved too', (tester) async {
    final h = await MapHarness.pump(tester);
    await tester.drag(
      find.byKey(FakeMapEngine.surfaceKey),
      const Offset(0, 100),
    );
    h.location.result = (lat: 50.06, lng: 19.94);
    await tester.tap(find.byType(LocateMeFab));
    await tester.pumpAndSettle();
    final call = h.engine.flyToCalls.single;
    expect((call.lat, call.lng, call.zoom), (50.06, 19.94, 15));
  });

  testWidgets('abroad the map stays on Warsaw until locate-me is tapped',
      (tester) async {
    final h = await MapHarness.pump(tester, location: (lat: 52.52, lng: 13.4));
    expect(h.engine.flyToCalls, isEmpty);
    expect(find.text('2 miejsca w tym widoku'), findsOneWidget);

    await tester.tap(find.byType(LocateMeFab));
    await tester.pumpAndSettle();
    final call = h.engine.flyToCalls.single;
    expect((call.lat, call.lng, call.zoom), (52.52, 13.4, 15));
  });

  testWidgets('a location found late leaves a place the user opened alone',
      (tester) async {
    final h = await MapHarness.pump(tester);
    h.engine.tapMarker(karim.id);
    await tester.pumpAndSettle();
    h.engine.flyToCalls.clear();

    h.location.result = (lat: 50.06, lng: 19.94);
    h.container.invalidate(locationProvider);
    await tester.pumpAndSettle();
    expect(h.engine.userLocation, (lat: 50.06, lng: 19.94));
    expect(h.engine.flyToCalls, isEmpty);
  });

  group('languages (TC-13)', () {
    const expected = {
      'pl': ('Szukaj na mapie…', '2 miejsca w tym widoku'),
      'en': ('Search on the map…', '2 places in this view'),
      'ar': ('ابحث على الخريطة…', 'مكانان في هذا العرض'),
    };
    for (final MapEntry(key: code, value: texts) in expected.entries) {
      testWidgets(code, (tester) async {
        final h = await MapHarness.pump(tester, locale: Locale(code));
        expect(find.text(texts.$1), findsOneWidget);
        expect(find.text(texts.$2), findsOneWidget);

        h.engine.tapMarker(karim.id);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final rtl = Directionality.of(tester.element(find.byType(MapScreen))) ==
            TextDirection.rtl;
        expect(rtl, code == 'ar');
        final closeX = tester.getCenter(find.byIcon(Icons.close)).dx;
        expect(closeX, rtl ? lessThan(206) : greaterThan(206));
      });
    }
  });
}
