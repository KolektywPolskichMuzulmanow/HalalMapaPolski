import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/map/map_engine.dart';
import 'package:halal_map_polskie/core/places/data/bookmark_repository.dart';
import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';
import 'package:halal_map_polskie/features/home/presentation/state/home_notifier.dart';
import 'package:halal_map_polskie/features/map/map_screen.dart';
import 'package:halal_map_polskie/features/map/presentation/state/map_providers.dart';
import 'package:halal_map_polskie/features/saved/saved_screen.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../../helpers/pump_app.dart';
import '../../support/fake_map_engine.dart';
import '../../support/fake_shop_repository.dart';

/// A shop repository that must never be asked: shops have no location, so
/// map, list, Saved and place counts must not depend on them (006 FR-033).
class _ForbiddenShopRepository implements ShopRepository {
  int calls = 0;

  @override
  Future<ShopListResult> fetch(ShopSection section) {
    calls++;
    throw StateError('shops must not be loaded by $section consumers');
  }
}

void main() {
  test('place counts and map lists never read the shop lists', () async {
    final forbidden = _ForbiddenShopRepository();
    final container = ProviderContainer(
      overrides: [
        placesProvider.overrideWith((ref) async => kSamplePlaces),
        shopRepositoryProvider.overrideWithValue(forbidden),
      ],
    );
    addTearDown(container.dispose);
    await container.read(placesProvider.future);

    expect(container.read(totalPlaceCountProvider), kSamplePlaces.length);
    expect(container.read(visiblePlacesProvider), isNotEmpty);
    expect(container.read(categoryFilteredProvider), isNotEmpty);
    expect(forbidden.calls, 0);
  });

  testWidgets('the Map screen shows places, never shops (TC-14)',
      (tester) async {
    final forbidden = _ForbiddenShopRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapEngineProvider.overrideWithValue(FakeMapEngine()),
          mapStyleProvider(false).overrideWith((ref) async => '{}'),
          placesProvider.overrideWith((ref) async => kSamplePlaces),
          shopRepositoryProvider.overrideWithValue(forbidden),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MapScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(forbidden.calls, 0);
    for (final shop in [...kMeatShops, ...kClothingShops]) {
      expect(find.textContaining(shop.name), findsNothing);
    }
  });

  testWidgets('Saved never lists shops, even when shop data is loaded',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesProvider.overrideWith((ref) async => kSamplePlaces),
          bookmarkRepositoryProvider.overrideWithValue(
            FakeBookmarkRepository({kSamplePlaces.first.id}),
          ),
          shopRepositoryProvider.overrideWithValue(fakeShopsLoaded()),
        ],
        child: routedHost(const SavedScreen(), reduceMotion: true),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text(kSamplePlaces.first.name), findsOneWidget);
    for (final shop in [...kMeatShops, ...kClothingShops]) {
      expect(find.textContaining(shop.name), findsNothing);
    }
  });
}
