import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/env/env.dart';
import 'package:halal_map_polskie/core/links/external_link_launcher.dart';
import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';
import 'package:halal_map_polskie/core/shops/presentation/shop_row.dart';
import 'package:halal_map_polskie/core/shops/presentation/shop_row_skeleton.dart';
import 'package:halal_map_polskie/features/shops/presentation/shops_screen.dart';

import '../../helpers/pump_app.dart';
import '../../support/fake_external_link_launcher.dart';
import '../../support/fake_shop_repository.dart';

/// Never completes — keeps a section in its loading state.
class _PendingShopRepository implements ShopRepository {
  @override
  Future<ShopListResult> fetch(ShopSection section) =>
      Completer<ShopListResult>().future;
}

Future<FakeExternalLinkLauncher> _pump(
  WidgetTester tester,
  ShopRepository repo, {
  Locale locale = const Locale('pl'),
  bool linkSucceeds = true,
}) async {
  final launcher = FakeExternalLinkLauncher(result: linkSucceeds);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, __) => null, // assert error states without auto-retry timers
      overrides: [
        shopRepositoryProvider.overrideWithValue(repo),
        externalLinkLauncherProvider.overrideWithValue(launcher),
      ],
      child: localizedHost(const ShopsScreen(), locale: locale),
    ),
  );
  await tester.pump(); // let the fake futures resolve
  return launcher;
}

double _y(WidgetTester tester, String text) =>
    tester.getTopLeft(find.textContaining(text)).dy;

void main() {
  testWidgets('opens on Mięso halal, shops in sheet order (FR-022/023, TC-10)',
      (tester) async {
    await _pump(tester, fakeShopsLoaded());

    expect(find.text('E-sklepy'), findsOneWidget);
    expect(find.byType(ShopRow), findsNWidgets(kMeatShops.length));
    expect(_y(tester, 'Halal4Poland'), lessThan(_y(tester, 'Mustafa')));
    expect(_y(tester, 'Mustafa'), lessThan(_y(tester, 'Desi Polska')));
    expect(find.textContaining('Sofi'), findsNothing);
  });

  testWidgets('switching to Odzież shows the clothing shops', (tester) async {
    await _pump(tester, fakeShopsLoaded());

    await tester.tap(find.text('Odzież'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sofi Collections'), findsOneWidget);
    expect(find.textContaining('Al-Istabraq'), findsOneWidget);
    expect(find.textContaining('Halal4Poland'), findsNothing);
  });

  testWidgets('shows pulsing skeleton rows while loading', (tester) async {
    await _pump(tester, _PendingShopRepository());

    expect(
      find.byType(ShopRowSkeleton),
      findsNWidgets(ShopsScreen.skeletonRows),
    );
    expect(find.byType(ShopRow), findsNothing);
    await tester.pumpWidget(const SizedBox()); // dispose the pulse ticker
  });

  testWidgets('empty sheet → empty message, Suggest still available',
      (tester) async {
    await _pump(
      tester,
      FakeShopRepository({
        ShopSection.meat: fresh(const []),
        ShopSection.clothing: fresh(kClothingShops),
      }),
    );

    expect(find.text('Brak sklepów w tej kategorii'), findsOneWidget);
    expect(find.text('Zaproponuj sklep'), findsOneWidget);
  });

  testWidgets('load error without cache → message + Retry re-fetches (TC-17)',
      (tester) async {
    final repo = FakeShopRepository({
      ShopSection.meat: const ShopLoadException(ShopSection.meat, 'offline'),
      ShopSection.clothing: fresh(kClothingShops),
    });
    await _pump(tester, repo);

    expect(find.text('Nie udało się wczytać sklepów'), findsOneWidget);
    final before = repo.calls.where((s) => s == ShopSection.meat).length;

    repo.results[ShopSection.meat] = fresh(kMeatShops);
    await tester.tap(find.text('Spróbuj ponownie'));
    await tester.pump();
    await tester.pump();

    expect(repo.calls.where((s) => s == ShopSection.meat).length, before + 1);
    expect(find.byType(ShopRow), findsNWidgets(kMeatShops.length));
  });

  testWidgets('offline with a cached copy shows the lists (TC-16)',
      (tester) async {
    await _pump(
      tester,
      FakeShopRepository({
        ShopSection.meat: ShopListResult(shops: kMeatShops, isStale: true),
        ShopSection.clothing:
            ShopListResult(shops: kClothingShops, isStale: true),
      }),
    );

    expect(find.byType(ShopRow), findsNWidgets(kMeatShops.length));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('pull-to-refresh reloads both sections (FR-028, TC-15)',
      (tester) async {
    final repo = fakeShopsLoaded();
    await _pump(tester, repo);
    repo.calls.clear();

    await tester.fling(find.byType(ShopRow).first, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(repo.calls, unorderedEquals(ShopSection.values));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('refresh that cannot reach the sheet keeps the list and says so',
      (tester) async {
    final repo = fakeShopsLoaded();
    await _pump(tester, repo);
    repo.results[ShopSection.clothing] =
        ShopListResult(shops: kClothingShops, isStale: true);

    await tester.fling(find.byType(ShopRow).first, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Nie udało się odświeżyć'), findsOneWidget);
    expect(find.byType(ShopRow), findsNWidgets(kMeatShops.length));
  });

  testWidgets('tapping a shop opens its exact link (FR-025/026, TC-11)',
      (tester) async {
    final launcher = await _pump(tester, fakeShopsLoaded());

    await tester.tap(find.textContaining('Mustafa'));
    await tester.pump();

    expect(
      launcher.opened,
      [Uri.parse('https://mustafasklepmiesny.pl/?srsltid=AfmBOoq8')],
    );
  });

  testWidgets('a failed launch shows the shared link-failure message',
      (tester) async {
    await _pump(tester, fakeShopsLoaded(), linkSucceeds: false);

    await tester.tap(find.textContaining('Halal4Poland'));
    await tester.pumpAndSettle();

    expect(find.text('Nie udało się otworzyć linku'), findsOneWidget);
  });

  testWidgets('Zaproponuj sklep opens the Suggest-a-place form (FR-030, TC-12)',
      (tester) async {
    final launcher = await _pump(tester, fakeShopsLoaded());

    await tester.tap(find.text('Zaproponuj sklep'));
    await tester.pump();

    expect(launcher.opened, [Uri.parse(Env.suggestFormUrl)]);
  });

  testWidgets('Suggest button label uses the app typeface (FR-011)',
      (tester) async {
    await _pump(tester, fakeShopsLoaded());

    final label = tester.renderObject<RenderParagraph>(
      find.text('Zaproponuj sklep'),
    );
    expect(label.text.style?.fontFamily, 'TeXGyreHeros');
  });

  testWidgets('English labels', (tester) async {
    await _pump(tester, fakeShopsLoaded(), locale: const Locale('en'));

    expect(find.text('E-shops'), findsOneWidget);
    expect(find.text('Halal meat'), findsOneWidget);
    expect(find.text('Clothing'), findsOneWidget);
    expect(find.text('Suggest a shop'), findsOneWidget);
  });

  testWidgets(
      'Arabic: RTL with Arabic labels; shop names untranslated (FR-027)',
      (tester) async {
    await _pump(tester, fakeShopsLoaded(), locale: const Locale('ar'));

    expect(
      Directionality.of(tester.element(find.byType(ShopsScreen))),
      TextDirection.rtl,
    );
    expect(find.text('لحوم حلال'), findsOneWidget);
    expect(find.text('اقترح متجرًا'), findsOneWidget);
    expect(find.textContaining('Halal4Poland'), findsOneWidget);
  });
}
