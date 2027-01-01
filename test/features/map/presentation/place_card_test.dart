import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/features/home/presentation/state/bookmarks_notifier.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_filter_notifier.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_selection_notifier.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/locate_me_fab.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/place_card.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/sheet_surface.dart';

import '../../../support/map_harness.dart';

Future<MapHarness> _openKarim(
  WidgetTester tester, {
  bool reduceMotion = false,
  double textScale = 1,
}) async {
  final h = await MapHarness.pump(
    tester,
    reduceMotion: reduceMotion,
    textScale: textScale,
  );
  h.engine.tapMarker(karim.id);
  await tester.pumpAndSettle();
  return h;
}

void main() {
  testWidgets(
      'tapping a pin opens its card, lifts the pin and centres it in '
      'the free area, keeping the zoom (TC-3)', (tester) async {
    final h = await _openKarim(tester);

    expect(find.byType(PlaceCard), findsOneWidget);
    expect(h.engine.selected?.id, karim.id);

    final call = h.engine.flyToCalls.single;
    expect((call.lat, call.lng, call.zoom), (karim.lat, karim.lng, null));
    expect(call.padding.bottom, tester.getSize(find.byType(PlaceCard)).height);
    expect(call.padding.top, greaterThan(68));
  });

  testWidgets('shows only what the data has (TC-8)', (tester) async {
    final h = await _openKarim(tester);
    final card = find.byType(PlaceCard);
    Finder inCard(String t) =>
        find.descendant(of: card, matching: find.text(t));

    expect(inCard('Bistro Karim'), findsOneWidget);
    expect(inCard('Restauracje'), findsOneWidget, reason: 'no distance');
    expect(inCard('Kebab i falafel'), findsOneWidget);

    h.engine.tapMarker(meczet.id);
    await tester.pumpAndSettle();
    expect(inCard('Meczety · Godziny modlitw'), findsOneWidget);
  });

  testWidgets('shows the distance when located', (tester) async {
    final h =
        await MapHarness.pump(tester, location: (lat: 52.235, lng: 21.02));
    h.engine.tapMarker(karim.id);
    await tester.pumpAndSettle();
    expect(find.textContaining('Restauracje · 1,4 km'), findsOneWidget);
  });

  testWidgets('Navigate, Save and Details work', (tester) async {
    final h = await _openKarim(tester);

    await tester.tap(find.text('Nawiguj'));
    expect(h.launcher.opened, [karim]);

    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();
    expect(h.container.read(bookmarksProvider), {karim.id});
    expect(find.text('Zapisane'), findsOneWidget);

    await tester.tap(find.text('Szczegóły'));
    await tester.pumpAndSettle();
    expect(find.text('details ${karim.id}'), findsOneWidget);
  });

  testWidgets(
      'picking a row zooms in, and closing returns to the sheet as it '
      'was (TC-9)', (tester) async {
    final h = await MapHarness.pump(tester);
    await tester.tap(find.byType(SheetHandle));
    await tester.pumpAndSettle();
    final before = tester.getSize(find.byType(SheetSurface)).height;

    await tester.tap(find.text('Meczet Łazienki'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaceCard), findsOneWidget);
    expect(h.engine.flyToCalls.single.zoom, 15);

    await tester.tap(find.byTooltip('Zamknij kartę miejsca'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaceCard), findsNothing);
    expect(h.engine.selected, isNull);
    expect(tester.getSize(find.byType(SheetSurface)).height, before);
  });

  testWidgets('a tap on empty map closes the card (TC-9)', (tester) async {
    final h = await _openKarim(tester);
    h.engine.tapMap();
    await tester.pumpAndSettle();
    expect(find.byType(PlaceCard), findsNothing);
  });

  testWidgets('a downward swipe closes the card (TC-9)', (tester) async {
    await _openKarim(tester);
    await tester.fling(find.text('Bistro Karim'), const Offset(0, 80), 800);
    await tester.pumpAndSettle();
    expect(find.byType(PlaceCard), findsNothing);
  });

  testWidgets('system back closes the card, then lowers the sheet (TC-9)',
      (tester) async {
    final h = await MapHarness.pump(tester);
    await tester.tap(find.byType(SheetHandle));
    await tester.pumpAndSettle();
    h.engine.tapMarker(karim.id);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PlaceCard), findsNothing);
    expect(
      tester.getSize(find.byType(SheetSurface)).height,
      closeTo(360, 1),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SheetSurface)).height, closeTo(64, 1));
  });

  testWidgets('filtering the place away closes its card', (tester) async {
    final h = await _openKarim(tester);
    h.container
        .read(activeCategoriesProvider.notifier)
        .selectOnly(Category.masjid);
    await tester.pumpAndSettle();
    expect(h.container.read(selectedPlaceIdProvider), isNull);
    expect(find.byType(PlaceCard), findsNothing);
  });

  testWidgets('the locate button sits above the card (TC-10)', (tester) async {
    await _openKarim(tester);
    expect(
      tester.getBottomLeft(find.byType(LocateMeFab)).dy,
      tester.getTopLeft(find.byType(PlaceCard)).dy - 12,
    );
  });

  testWidgets(
      'reduced motion: the card is there at once and the camera jumps '
      '(TC-12)', (tester) async {
    final h = await MapHarness.pump(tester, reduceMotion: true);
    h.engine.tapMarker(karim.id);
    await tester.pump();
    await tester.pump();
    expect(tester.getBottomLeft(find.byType(PlaceCard)).dy, 800);
    expect(h.engine.flyToCalls.single.animate, isFalse);
  });

  testWidgets('works at double text size', (tester) async {
    await _openKarim(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Szczegóły').hitTestable(), findsOneWidget);
  });
}
