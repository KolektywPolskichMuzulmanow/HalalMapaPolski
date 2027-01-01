import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/links/external_link_launcher.dart';
import 'package:halal_map_polskie/core/places/data/bookmark_repository.dart';
import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/search/recent_searches_repository.dart';
import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';
import 'package:halal_map_polskie/core/shops/presentation/shop_row.dart';
import 'package:halal_map_polskie/features/home/presentation/home_screen.dart';
import 'package:halal_map_polskie/features/home/presentation/widgets/home_search_bar.dart';

import '../../../helpers/pump_app.dart';
import '../../../support/fake_external_link_launcher.dart';
import '../../../support/fake_shop_repository.dart';

class _Harness {
  _Harness(this.launcher, this.recents);
  final FakeExternalLinkLauncher launcher;
  final FakeRecentSearchesRepository recents;
}

/// Home with the search overlay open and [query] typed.
Future<_Harness> _search(
  WidgetTester tester,
  String query, {
  ShopRepository? shops,
}) async {
  final launcher = FakeExternalLinkLauncher();
  final recents = FakeRecentSearchesRepository();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, __) => null,
      overrides: [
        placesProvider.overrideWith((ref) async => kSamplePlaces),
        bookmarkRepositoryProvider.overrideWithValue(FakeBookmarkRepository()),
        recentSearchesRepositoryProvider.overrideWithValue(recents),
        shopRepositoryProvider.overrideWithValue(shops ?? fakeShopsLoaded()),
        externalLinkLauncherProvider.overrideWithValue(launcher),
      ],
      child: localizedHost(const HomeScreen(), reduceMotion: true),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.tap(find.byType(HomeSearchBar));
  await tester.pump();
  await tester.enterText(find.byType(TextField), query);
  await tester.pump();
  await tester.pump();
  return _Harness(launcher, recents);
}

double _y(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

void main() {
  testWidgets(
      'matches shop names ignoring case and Polish accents '
      '(FR-032, TC-13)', (tester) async {
    await _search(tester, 'MIESNY');

    expect(find.text('E-sklepy'), findsOneWidget);
    expect(find.textContaining('Mustafa Sklep Mięsny'), findsOneWidget);
    expect(find.text('Mięso halal'), findsOneWidget); // section label
  });

  testWidgets('shops come below the place results (TC-13a)', (tester) async {
    // "Halal" matches the place "Bar Halal" and the shop "Halal4Poland".
    await _search(tester, 'halal');

    expect(find.text('Bar Halal'), findsOneWidget);
    expect(find.textContaining('Halal4Poland'), findsOneWidget);
    expect(
      _y(tester, find.text('Bar Halal')),
      lessThan(_y(tester, find.text('E-sklepy'))),
    );
    expect(
      _y(tester, find.text('E-sklepy')),
      lessThan(_y(tester, find.textContaining('Halal4Poland'))),
    );
  });

  testWidgets('meat shops are listed before clothing shops', (tester) async {
    // "a" matches Halal4Poland (meat) and Al-Istabraq (clothing); a tall
    // viewport so the lazy result list builds every row.
    tester.view
      ..physicalSize = const Size(800, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _search(tester, 'a');

    final halal4 = _y(tester, find.textContaining('Halal4Poland'));
    final istabraq = _y(tester, find.textContaining('Al-Istabraq'));
    expect(halal4, lessThan(istabraq));
  });

  testWidgets('no E-sklepy heading when no shop matches', (tester) async {
    await _search(tester, 'Meczet');

    expect(find.text('E-sklepy'), findsNothing);
    expect(find.byType(ShopRow), findsNothing);
  });

  testWidgets('"no results" only when neither places nor shops match',
      (tester) async {
    await _search(tester, 'Sofi'); // shop only
    expect(find.text('Brak wyników'), findsNothing);
    expect(find.textContaining('Sofi Collections'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    expect(find.text('Brak wyników'), findsOneWidget);
  });

  testWidgets('shops that failed to load show one notice line (TC-13b)',
      (tester) async {
    await _search(
      tester,
      'Bar',
      shops: FakeShopRepository({
        ShopSection.meat: const ShopLoadException(ShopSection.meat, 'offline'),
        ShopSection.clothing: fresh(kClothingShops),
      }),
    );

    expect(find.text('Bar Halal'), findsOneWidget);
    expect(find.text('Nie udało się wczytać e-sklepów'), findsOneWidget);
    expect(find.text('Brak wyników'), findsNothing);
  });

  testWidgets('tapping a shop records the search and opens its link',
      (tester) async {
    final h = await _search(tester, 'sofi');

    await tester.tap(find.textContaining('Sofi Collections'));
    await tester.pump();

    expect(h.launcher.opened, [Uri.parse('https://www.soficollections.com/')]);
    expect(h.recents.load(), contains('sofi'));
    expect(find.text('Anuluj'), findsNothing); // overlay closed
  });

  testWidgets('place suggestions are unchanged by shops', (tester) async {
    // Place matching stays a plain lower-case "contains" (no accent folding),
    // exactly as before 006: "Bar" finds "Bar Halal" only.
    await _search(tester, 'Bar');

    expect(find.text('Bar Halal'), findsOneWidget);
    expect(find.text('Centrum Kultury Islamu'), findsNothing);
  });
}
