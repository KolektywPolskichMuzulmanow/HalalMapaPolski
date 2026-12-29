import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:halal_map_polskie/core/location/location_service.dart';
import 'package:halal_map_polskie/core/map/map_engine.dart';
import 'package:halal_map_polskie/core/maps/maps_launcher.dart';
import 'package:halal_map_polskie/core/places/data/bookmark_repository.dart';
import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';
import 'package:halal_map_polskie/core/search/recent_searches_repository.dart';
import 'package:halal_map_polskie/features/map/map_screen.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_providers.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../helpers/pump_app.dart';
import 'fake_location_service.dart';
import 'fake_map_engine.dart';

/// On screen at the start: Karim and Meczet are in central Warsaw.
final karim = Place.fromParts(
  name: 'Bistro Karim',
  category: Category.restaurant,
  lat: 52.235,
  lng: 21.0,
  comment: 'Kebab i falafel',
);
final meczet = Place.fromParts(
  name: 'Meczet Łazienki',
  category: Category.masjid,
  lat: 52.225,
  lng: 21.02,
  mawaqitLink: 'https://mawaqit.net/pl/test',
);

/// Off screen at the start (Gdańsk).
final orient = Place.fromParts(
  name: 'Sklep Orient',
  category: Category.shop,
  lat: 54.35,
  lng: 18.64,
);

/// The Map screen on a 412×800 dp phone, with everything external faked.
class MapHarness {
  MapHarness._(this.container, this.location);

  final ProviderContainer container;
  final FakeLocationService location;
  final launcher = FakeMapsLauncher();
  final engine = FakeMapEngine();

  static Future<MapHarness> pump(
    WidgetTester tester, {
    List<Place>? places,
    LatLng? location,
    Locale locale = const Locale('pl'),
    bool reduceMotion = false,
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(412, 800);
    addTearDown(tester.view.reset);

    late final MapHarness harness;
    final locationService = FakeLocationService(location);
    final container = ProviderContainer(
      overrides: [
        mapEngineProvider.overrideWith((ref) => harness.engine),
        mapsLauncherProvider.overrideWith((ref) => harness.launcher),
        mapStyleProvider(false).overrideWith((ref) async => '{}'),
        placesProvider
            .overrideWith((ref) async => places ?? [karim, meczet, orient]),
        locationServiceProvider.overrideWithValue(locationService),
        bookmarkRepositoryProvider.overrideWithValue(FakeBookmarkRepository()),
        recentSearchesRepositoryProvider
            .overrideWithValue(FakeRecentSearchesRepository()),
      ],
    );
    addTearDown(container.dispose);
    harness = MapHarness._(container, locationService);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const MapScreen()),
        GoRoute(
          path: '/place/:id',
          builder: (_, state) => Text('details ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: reduceMotion,
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return harness;
  }
}
