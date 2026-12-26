import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/features/map/presentation/pin_icons.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_filter_notifier.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_providers.dart';

import '../../../support/fake_map_engine.dart';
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

  testWidgets('the attribution button stays above the slim sheet (FR-008)',
      (tester) async {
    final h = await MapHarness.pump(tester);
    final sheetTop = tester.getTopLeft(find.text('2 miejsca w tym widoku')).dy;
    final mapBottom =
        tester.getBottomLeft(find.byKey(FakeMapEngine.surfaceKey)).dy;
    expect(h.engine.attributionBottom, greaterThan(mapBottom - sheetTop));
  });
}
