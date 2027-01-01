import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/domain/shop.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';

/// Test double for [ShopRepository] (006). Each section answers with a
/// programmable [ShopListResult] or throws the configured error.
class FakeShopRepository implements ShopRepository {
  FakeShopRepository(this.results);

  /// Per section: a [ShopListResult] to return, or an [Object] to throw.
  final Map<ShopSection, Object> results;

  /// Fetch calls per section, in order.
  final List<ShopSection> calls = <ShopSection>[];

  @override
  Future<ShopListResult> fetch(ShopSection section) async {
    calls.add(section);
    final result = results[section];
    if (result is ShopListResult) return result;
    throw result ?? ShopLoadException(section, StateError('no fake result'));
  }
}

Shop sampleShop(
  String name, {
  ShopSection section = ShopSection.meat,
  int position = 0,
  String url = 'https://example-shop.pl/',
  String? comment,
}) =>
    Shop(
      section: section,
      position: position,
      name: name,
      uri: Uri.parse(url),
      comment: comment,
    );

ShopListResult fresh(List<Shop> shops) =>
    ShopListResult(shops: shops, isStale: false);

/// Meat + clothing fakes shaped like the client's real sheets (2026-10-17).
final List<Shop> kMeatShops = <Shop>[
  sampleShop(
    'Halal4Poland',
    url: 'https://halal4poland.com/pl/',
    comment: 'Sklep z produktami halal',
  ),
  sampleShop(
    'Mustafa Sklep Mięsny',
    position: 1,
    url: 'https://mustafasklepmiesny.pl/?srsltid=AfmBOoq8',
    comment: 'Ponad 30 lat działalności',
  ),
  sampleShop(
    'Desi Polska',
    position: 2,
    url: 'https://desipolska.pl/product-category/products/halal-meat/',
  ),
];

final List<Shop> kClothingShops = <Shop>[
  sampleShop(
    'Sofi Collections',
    section: ShopSection.clothing,
    url: 'https://www.soficollections.com/',
    comment: 'skromne ubrania muzułmańskie',
  ),
  sampleShop(
    'Al-Istabraq',
    section: ShopSection.clothing,
    position: 1,
    url: 'https://www.instagram.com/alistabraq.store/?hl=en',
  ),
];

FakeShopRepository fakeShopsLoaded() => FakeShopRepository({
      ShopSection.meat: fresh(kMeatShops),
      ShopSection.clothing: fresh(kClothingShops),
    });
