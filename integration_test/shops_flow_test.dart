import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/app.dart';
import 'package:halal_map_polskie/core/env/env.dart';
import 'package:halal_map_polskie/core/links/external_link_launcher.dart';
import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';
import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/presentation/shop_row.dart';
import 'package:halal_map_polskie/core/storage/prefs_provider.dart';
import 'package:halal_map_polskie/features/auth/domain/onboarding_state.dart';
import 'package:halal_map_polskie/features/auth/presentation/state/locale_notifier.dart';
import 'package:halal_map_polskie/features/auth/presentation/state/onboarding_notifier.dart';
import 'package:halal_map_polskie/features/home/presentation/widgets/home_search_bar.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/support/fake_external_link_launcher.dart';
import '../test/support/fake_shop_repository.dart';

/// 006 US2: the E-sklepy tab end to end in the real app shell (fake data and
/// a fake link launcher, so nothing leaves the device).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('E-sklepy: browse both sections, open a shop, suggest a shop',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final launcher = FakeExternalLinkLauncher();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialLocaleProvider.overrideWithValue(AppLocale.pl),
          initialOnboardingCompletedProvider.overrideWithValue(true),
          sharedPreferencesProvider.overrideWithValue(prefs),
          placesProvider.overrideWith((ref) async => <Place>[]),
          shopRepositoryProvider.overrideWithValue(fakeShopsLoaded()),
          externalLinkLauncherProvider.overrideWithValue(launcher),
        ],
        child: const App(),
      ),
    );

    // Returning user: splash, then the tab shell. Home runs ambient loops, so
    // advance with bounded pumps instead of pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('E-sklepy').last);
    await tester.pump(const Duration(milliseconds: 500));

    // Mięso halal first, in sheet order.
    expect(find.byType(ShopRow), findsNWidgets(kMeatShops.length));
    final y = [
      for (final s in kMeatShops)
        tester.getTopLeft(find.textContaining(s.name)).dy,
    ];
    expect(y, orderedEquals([...y]..sort()));

    await tester.tap(find.text('Odzież'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.textContaining('Al-Istabraq'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      launcher.lastOpened,
      Uri.parse('https://www.instagram.com/alistabraq.store/?hl=en'),
    );

    await tester.tap(find.text('Zaproponuj sklep'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(launcher.lastOpened, Uri.parse(Env.suggestFormUrl));
  });

  testWidgets(
      'Home search finds a shop before E-sklepy is ever opened '
      '(TC-15a)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final launcher = FakeExternalLinkLauncher();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialLocaleProvider.overrideWithValue(AppLocale.pl),
          initialOnboardingCompletedProvider.overrideWithValue(true),
          sharedPreferencesProvider.overrideWithValue(prefs),
          placesProvider.overrideWith((ref) async => <Place>[]),
          shopRepositoryProvider.overrideWithValue(fakeShopsLoaded()),
          externalLinkLauncherProvider.overrideWithValue(launcher),
        ],
        child: const App(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byType(HomeSearchBar));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'sofi');
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('E-sklepy'), findsWidgets);
    await tester.tap(find.textContaining('Sofi Collections'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(launcher.lastOpened, Uri.parse('https://www.soficollections.com/'));
  });
}
