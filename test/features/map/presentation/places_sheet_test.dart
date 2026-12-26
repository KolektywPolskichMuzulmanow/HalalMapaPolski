import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_filter_notifier.dart';
import 'package:halal_map_polskie/features/map/presentation/state/sort.dart';
import 'package:halal_map_polskie/features/map/presentation/state/sort_notifier.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/list_row.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/locate_me_fab.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/map_search_bar.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/places_sheet.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/sheet_surface.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/sort_pill.dart';

import '../../../support/fake_map_engine.dart';
import '../../../support/map_harness.dart';

double _height(WidgetTester tester) =>
    tester.getSize(find.byType(SheetSurface)).height;

Future<void> _tapHandle(WidgetTester tester) async {
  await tester.tap(find.byType(SheetHandle));
  await tester.pumpAndSettle();
}

void main() {
  group('SheetHeights', () {
    final heights = SheetHeights.of(available: 800, slim: 64, top: 68);

    test('orders slim, half and full, leaving room for the search bar', () {
      expect(heights.slim, 0.08);
      expect(heights.half, 0.45);
      expect(heights.full, closeTo(0.915, 1e-9));
    });

    test('stays ordered on a very short map (landscape)', () {
      final short = SheetHeights.of(available: 230, slim: 64, top: 68);
      expect(short.slim, lessThan(short.half));
      expect(short.half, lessThan(short.full));
    });

    test('a slow release settles on the nearest height', () {
      expect(heights.settle(0.2, 0), heights.slim);
      expect(heights.settle(0.4, 0), heights.half);
      expect(heights.settle(0.8, 100), heights.full);
    });

    test('a flick goes one height in its direction', () {
      expect(heights.settle(0.1, 900), heights.half);
      expect(heights.settle(0.5, 900), heights.full);
      expect(heights.settle(0.6, -900), heights.half);
      expect(heights.settle(0.3, -900), heights.slim);
      expect(heights.settle(heights.full, 900), heights.full);
    });
  });

  testWidgets('rests slim, covering under a tenth of the map (NFR-001)',
      (tester) async {
    await MapHarness.pump(tester);
    expect(_height(tester), 64);
    expect(find.text('2 miejsca w tym widoku'), findsOneWidget);
  });

  testWidgets('tapping the handle steps slim, half, full, slim (TC-4)',
      (tester) async {
    await MapHarness.pump(tester);
    await _tapHandle(tester);
    expect(_height(tester), closeTo(360, 1));

    await _tapHandle(tester);
    final searchBottom = tester.getBottomLeft(find.byType(MapSearchBar)).dy;
    expect(tester.getTopLeft(find.byType(SheetSurface)).dy, searchBottom + 8);

    await _tapHandle(tester);
    expect(_height(tester), closeTo(64, 1));
  });

  testWidgets('dragging the header moves the sheet and snaps (TC-4)',
      (tester) async {
    await MapHarness.pump(tester);
    await tester.timedDrag(
      find.byType(SheetHandle),
      const Offset(0, -260),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(_height(tester), closeTo(360, 1));
  });

  testWidgets('dragging the map returns the sheet to slim (TC-5)',
      (tester) async {
    await MapHarness.pump(tester);
    await _tapHandle(tester);

    await tester.dragFrom(
      tester.getTopLeft(find.byKey(FakeMapEngine.surfaceKey)) +
          const Offset(200, 200),
      const Offset(60, 40),
    );
    await tester.pumpAndSettle();
    expect(_height(tester), closeTo(64, 1));
  });

  testWidgets('lists places in view first, then the others (TC-6)',
      (tester) async {
    await MapHarness.pump(tester);
    await _tapHandle(tester);

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Bistro Karim'), lessThan(top('Meczet Łazienki')));
    expect(top('Meczet Łazienki'), lessThan(top('Poza widokiem')));
    expect(top('Poza widokiem'), lessThan(top('Sklep Orient')));
  });

  testWidgets('the filter applies to both parts, and zero is said in words',
      (tester) async {
    final h = await MapHarness.pump(tester);
    h.container
        .read(activeCategoriesProvider.notifier)
        .selectOnly(Category.shop);
    await tester.pumpAndSettle();
    await _tapHandle(tester);

    expect(find.text('Brak miejsc w tym widoku'), findsOneWidget);
    expect(find.byType(ListRow), findsOneWidget);
    expect(find.text('Sklep Orient'), findsOneWidget);
  });

  testWidgets('without a location the sort says alphabetical, not nearest',
      (tester) async {
    await MapHarness.pump(tester);
    expect(find.text('Alfabetycznie'), findsOneWidget);
    expect(find.text('Najbliższe'), findsNothing);
  });

  testWidgets('the sort can be changed (003 FR-020)', (tester) async {
    final h = await MapHarness.pump(tester, location: (lat: 52.23, lng: 21.01));
    expect(find.text('Najbliższe'), findsOneWidget);

    await tester.tap(find.byType(SortPill));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wg kategorii'));
    await tester.pumpAndSettle();
    expect(h.container.read(sortModeProvider), SortMode.category);
  });

  testWidgets('a row has a working Navigate button', (tester) async {
    final h = await MapHarness.pump(tester);
    await _tapHandle(tester);
    await tester.tap(find.byTooltip('Nawiguj').first);
    expect(h.launcher.opened, [karim]);
  });

  testWidgets('the locate button rides above the sheet, gone at full (TC-10)',
      (tester) async {
    await MapHarness.pump(tester);
    for (var i = 0; i < 2; i++) {
      final fab = tester.getBottomLeft(find.byType(LocateMeFab)).dy;
      expect(fab, tester.getTopLeft(find.byType(SheetSurface)).dy - 12);
      await _tapHandle(tester);
    }
    expect(find.byType(LocateMeFab), findsNothing);
  });

  testWidgets('returns to the same height after the keyboard closes',
      (tester) async {
    await MapHarness.pump(tester);
    for (final expected in [64.0, 360.0]) {
      expect(_height(tester), closeTo(expected, 1));
      // The keyboard slides in and out over many frames.
      for (var i = 0; i <= 40; i++) {
        final open = i <= 20 ? i / 20 : (40 - i) / 20;
        tester.view.physicalSize = Size(412, 800 - 300 * open);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(_height(tester), closeTo(expected, 1));
      expect(
        tester.getBottomLeft(find.byType(LocateMeFab)).dy,
        closeTo(800 - expected - 12, 1),
      );
      await _tapHandle(tester);
    }
  });

  testWidgets('works at double text size', (tester) async {
    await MapHarness.pump(tester, textScale: 2);
    expect(_height(tester), 84);
    await _tapHandle(tester);
    expect(tester.takeException(), isNull);
  });
}
