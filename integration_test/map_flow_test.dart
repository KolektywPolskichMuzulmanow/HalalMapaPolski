import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/location/distance.dart';
import 'package:halal_map_polskie/core/location/location_service.dart';
import 'package:halal_map_polskie/core/places/data/bookmark_repository.dart';
import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';
import 'package:halal_map_polskie/features/map/map_screen.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_providers.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/map_view.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/place_card.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';
import 'package:integration_test/integration_test.dart';

/// The Map tab with the real MapLibre engine on a device or emulator
/// (007 TC-1, TC-2, TC-3, TC-9). Places are fixed and location is off, so the
/// result does not depend on the live list. Run with the tiles key:
///
///   flutter test integration_test/map_flow_test.dart \
///     --dart-define-from-file=dart_define.local.json
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Place place(String name, double lat, double lng) => Place.fromParts(
        name: name,
        category: Category.restaurant,
        lat: lat,
        lng: lng,
      );

  /// Lets the native map work for [seconds] while frames keep coming.
  Future<void> run(WidgetTester tester, double seconds) async {
    final end =
        DateTime.now().add(Duration(milliseconds: (seconds * 1000).round()));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Touches the native map: presses at [from], moves by [by], lets go.
  ///
  /// Not `tester.tapAt`: its events carry no time, and Android's gesture
  /// detector takes a touch from "long ago" for a long press.
  Future<void> touch(
    WidgetTester tester,
    Offset from, {
    Offset by = Offset.zero,
  }) async {
    Duration now() => tester.binding.currentSystemFrameTimeStamp;
    const steps = 20;
    await tester.pump();
    final gesture = await tester.createGesture();
    await gesture.down(from, timeStamp: now());
    await tester.pump(const Duration(milliseconds: 16));
    if (by != Offset.zero) {
      for (var i = 1; i <= steps; i++) {
        await gesture.moveTo(from + by * (i / steps), timeStamp: now());
        await tester.pump(const Duration(milliseconds: 16));
      }
    }
    await gesture.up(timeStamp: now());
  }

  Future<ProviderContainer> open(
    WidgetTester tester,
    List<Place> places,
  ) async {
    final container = ProviderContainer(
      overrides: [
        placesProvider.overrideWith((ref) async => places),
        locationServiceProvider.overrideWithValue(_NoLocation()),
        bookmarkRepositoryProvider.overrideWithValue(_MemoryBookmarks()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MapScreen(),
        ),
      ),
    );
    await run(tester, 8);
    return container;
  }

  testWidgets('a pin can be dragged across, tapped and closed', (tester) async {
    // At the starting camera's centre, so its pin is mid-screen.
    final container =
        await open(tester, [place('Centrum', kWarsawLat, kWarsawLng)]);
    final onPin = tester.getCenter(find.byType(MapView)) - const Offset(0, 25);

    await touch(tester, onPin);
    await run(tester, 2);
    expect(find.byType(PlaceCard), findsOneWidget);

    await tester.tap(find.byTooltip('Zamknij kartę miejsca'));
    await run(tester, 1);
    expect(find.byType(PlaceCard), findsNothing);

    // The card opening moved the pin to the middle of the free area; a long
    // drag from there must move the map rather than be swallowed by the pin.
    final before = container.read(mapBoundsProvider)!;
    await touch(tester, onPin, by: const Offset(0, 200));
    await run(tester, 2);
    final after = container.read(mapBoundsProvider)!;
    expect(after.north, greaterThan(before.north));
  });

  testWidgets('tapping a cluster zooms in', (tester) async {
    final container = await open(tester, [
      place('A', kWarsawLat, kWarsawLng),
      place('B', kWarsawLat + 0.0004, kWarsawLng + 0.0004),
    ]);
    final before = container.read(mapBoundsProvider)!;

    await touch(tester, tester.getCenter(find.byType(MapView)));
    await run(tester, 2);
    final after = container.read(mapBoundsProvider)!;
    expect(
      after.north - after.south,
      lessThan((before.north - before.south) / 2),
    );
    expect(find.byType(PlaceCard), findsNothing);
  });
}

class _NoLocation implements LocationService {
  @override
  Future<LatLng?> currentLatLng() async => null;
}

class _MemoryBookmarks implements BookmarkRepository {
  @override
  Set<String> load() => {};

  @override
  Future<void> save(Set<String> placeIds) async {}
}
