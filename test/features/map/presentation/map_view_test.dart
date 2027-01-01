import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/features/map/presentation/pin_icons.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_filter_notifier.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_providers.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/locate_me_fab.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/map_attribution.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/place_card.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/sheet_surface.dart';

import '../../../support/map_harness.dart';

void main() {
  testWidgets('hands every place to the map as a pin of its category',
      (tester) async {
    final h = await MapHarness.pump(tester);
    expect(
      {for (final m in h.engine.markers) m.id: m.icon},
      {
        karim.id: pinIconName(Category.restaurant),
        meczet.id: pinIconName(Category.masjid),
        orient.id: pinIconName(Category.shop),
      },
    );
  });

  testWidgets('the category filter changes the pins', (tester) async {
    final h = await MapHarness.pump(tester);
    h.container
        .read(activeCategoriesProvider.notifier)
        .selectOnly(Category.masjid);
    await tester.pumpAndSettle();
    expect(h.engine.markers.map((m) => m.id), [meczet.id]);
  });

  testWidgets('tapping a cluster zooms in on it (TC-2)', (tester) async {
    final h = await MapHarness.pump(tester);
    h.engine.tapCluster(52.23, 21.01);
    final call = h.engine.flyToCalls.single;
    expect((call.lat, call.lng, call.zoom), (52.23, 21.01, 14));
  });

  testWidgets('the visible area follows the camera once it settles',
      (tester) async {
    final h = await MapHarness.pump(tester);
    expect(h.container.read(mapListProvider).inView, [karim, meczet]);

    h.engine.moveCamera(orient.lat, orient.lng);
    await tester.pump(const Duration(milliseconds: 50));
    expect(h.container.read(mapListProvider).inView, [karim, meczet]);

    await tester.pump(const Duration(milliseconds: 150));
    expect(h.container.read(mapListProvider).inView, [orient]);
  });

  testWidgets('a known location is shown and centred, keeping the zoom',
      (tester) async {
    final h = await MapHarness.pump(tester, location: (lat: 50.06, lng: 19.94));
    expect(h.engine.userLocation, (lat: 50.06, lng: 19.94));
    final call = h.engine.flyToCalls.single;
    expect((call.lat, call.lng, call.zoom), (50.06, 19.94, null));
  });

  testWidgets('without a location nothing moves', (tester) async {
    final h = await MapHarness.pump(tester);
    expect(h.engine.userLocation, isNull);
    expect(h.engine.flyToCalls, isEmpty);
  });

  group('the map credits (FR-008)', () {
    final credits = find.byType(MapAttribution);

    testWidgets('show above the slim sheet, then above the card',
        (tester) async {
      final h = await MapHarness.pump(tester);
      final atRest = tester.getRect(credits);
      final sheet = tester.getRect(find.byType(SheetSurface));
      expect(atRest.bottom, lessThanOrEqualTo(sheet.top));

      h.engine.tapMarker(karim.id);
      await tester.pumpAndSettle();
      final card = tester.getRect(find.byType(PlaceCard));
      expect(tester.getRect(credits).bottom, lessThanOrEqualTo(card.top));
      expect(card.top, lessThan(atRest.top));
    });

    for (final locale in const [Locale('pl'), Locale('ar')]) {
      testWidgets(
          'are on the left, clear of the locate button (${locale.languageCode})',
          (tester) async {
        await MapHarness.pump(tester, locale: locale, textScale: 2);
        final bar = tester.getRect(credits);
        expect(bar.left, lessThan(20));
        expect(
          bar.right,
          lessThan(tester.getRect(find.byType(LocateMeFab)).left),
        );
      });
    }
  });
}
