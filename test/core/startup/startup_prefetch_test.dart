import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';
import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';
import 'package:halal_map_polskie/core/startup/startup_prefetch.dart';

import '../../support/fake_shop_repository.dart';

void main() {
  test('starts loading places and both shop sections (FR-028)', () async {
    var placeLoads = 0;
    final shops = fakeShopsLoaded();
    final container = ProviderContainer(
      overrides: [
        placesProvider.overrideWith((ref) async {
          placeLoads++;
          return <Place>[];
        }),
        shopRepositoryProvider.overrideWithValue(shops),
      ],
    );
    addTearDown(container.dispose);

    prefetchStartupData(container.read);
    await Future<void>.delayed(Duration.zero);

    expect(placeLoads, 1);
    expect(shops.calls, unorderedEquals(ShopSection.values));
    expect(
      container.read(shopListProvider(ShopSection.clothing)).value?.shops,
      kClothingShops,
    );
  });

  test('never throws when the loads fail', () async {
    final container = ProviderContainer(
      retry: (_, __) => null, // no automatic retries in this test
      overrides: [
        placesProvider.overrideWith((ref) async => throw Exception('offline')),
        shopRepositoryProvider.overrideWithValue(
          FakeShopRepository({
            ShopSection.meat: Exception('offline'),
            ShopSection.clothing: Exception('offline'),
          }),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(() => prefetchStartupData(container.read), returnsNormally);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(shopListProvider(ShopSection.meat)).hasError, isTrue);
  });
}
