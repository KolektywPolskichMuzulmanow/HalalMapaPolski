import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockDio extends Mock implements Dio {}

const _csv =
    'Name,Contact info,Comments\nHalal4Poland,https://halal4poland.com/pl/,\n';
const _emptySheet = 'Name,Contact info,Comments\n';

Response<String> _resp(String body) => Response<String>(
      data: body,
      requestOptions: RequestOptions(path: '/'),
      statusCode: 200,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => registerFallbackValue(Options()));

  late _MockDio dio;

  Future<GoogleSheetShopRepository> repoWith(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    return GoogleSheetShopRepository(
      dio,
      await SharedPreferences.getInstance(),
      sheetIdFor: (s) => 'sheet-${s.name}',
    );
  }

  void serve(String body) =>
      when(() => dio.get<String>(any(), options: any(named: 'options')))
          .thenAnswer((_) async => _resp(body));

  void fail() =>
      when(() => dio.get<String>(any(), options: any(named: 'options')))
          .thenThrow(DioException(requestOptions: RequestOptions(path: '/')));

  setUp(() => dio = _MockDio());

  test('requests the section sheet CSV export', () async {
    serve(_csv);
    final repo = await repoWith({});

    await repo.fetch(ShopSection.clothing);

    verify(
      () => dio.get<String>(
        'https://docs.google.com/spreadsheets/d/sheet-clothing/export?format=csv',
        options: any(named: 'options'),
      ),
    ).called(1);
  });

  test('success parses, caches, and is not stale', () async {
    serve(_csv);
    final repo = await repoWith({});

    final result = await repo.fetch(ShopSection.meat);

    expect(result.isStale, isFalse);
    expect(result.shops.single.name, 'Halal4Poland');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('shops_cache_meat_csv'), _csv);
  });

  test('failure with a cache returns the cached shops as stale', () async {
    fail();
    final repo = await repoWith({'shops_cache_meat_csv': _csv});

    final result = await repo.fetch(ShopSection.meat);

    expect(result.isStale, isTrue);
    expect(result.shops.single.name, 'Halal4Poland');
  });

  test('failure without a cache throws ShopLoadException', () async {
    fail();
    final repo = await repoWith({});

    expect(
      () => repo.fetch(ShopSection.meat),
      throwsA(isA<ShopLoadException>()),
    );
  });

  test('an empty valid sheet returns [] and overwrites the cache', () async {
    serve(_emptySheet);
    final repo = await repoWith({'shops_cache_meat_csv': _csv});

    final result = await repo.fetch(ShopSection.meat);

    expect(result.shops, isEmpty);
    expect(result.isStale, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('shops_cache_meat_csv'), _emptySheet);
  });

  test('an HTML sign-in page falls back to the cache', () async {
    serve('<!DOCTYPE html><html><body>Sign in</body></html>');
    final repo = await repoWith({'shops_cache_clothing_csv': _csv});

    final result = await repo.fetch(ShopSection.clothing);

    expect(result.isStale, isTrue);
    expect(result.shops, hasLength(1));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('shops_cache_clothing_csv'), _csv);
  });

  test('sections cache independently', () async {
    serve(_csv);
    final repo = await repoWith({});

    await repo.fetch(ShopSection.meat);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('shops_cache_clothing_csv'), isNull);
  });
}
