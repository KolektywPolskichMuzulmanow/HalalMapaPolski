import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:halal_map_polskie/core/places/data/place_repository.dart';
import 'package:halal_map_polskie/core/places/domain/place.dart';
import 'package:halal_map_polskie/core/shops/data/shop_repository.dart';
import 'package:halal_map_polskie/core/shops/domain/shop_section.dart';
import 'package:halal_map_polskie/core/startup/launch_clock.dart';
import 'package:halal_map_polskie/features/auth/domain/onboarding_state.dart';
import 'package:halal_map_polskie/features/auth/presentation/screens/splash_screen.dart';
import 'package:halal_map_polskie/features/auth/presentation/state/locale_notifier.dart';
import 'package:halal_map_polskie/features/auth/presentation/state/onboarding_notifier.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../../../../support/fake_shop_repository.dart';

Future<FakeShopRepository> _pump(
  WidgetTester tester, {
  required bool onboardingCompleted,
  Duration elapsed = const Duration(milliseconds: 200),
  String locale = 'pl',
}) async {
  final shops = fakeShopsLoaded();
  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/home', builder: (_, __) => const Text('HOME')),
      GoRoute(
        path: '/onboarding/intro',
        builder: (_, __) => const Text('INTRO'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        initialLocaleProvider.overrideWithValue(AppLocale.fromCode(locale)),
        initialOnboardingCompletedProvider.overrideWithValue(
          onboardingCompleted,
        ),
        launchElapsedProvider.overrideWithValue(() => elapsed),
        placesProvider.overrideWith((ref) async => <Place>[]),
        shopRepositoryProvider.overrideWithValue(shops),
      ],
      child: MaterialApp.router(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  return shops;
}

/// Width and height from a PNG header.
(int, int) _pngSize(String path) {
  final header = ByteData.sublistView(File(path).readAsBytesSync(), 16, 24);
  return (header.getUint32(0), header.getUint32(4));
}

void main() {
  testWidgets(
      'first launch: artwork for 1.5 s from app start, then onboarding '
      '(FR-009, TC-5a)', (tester) async {
    await _pump(tester, onboardingCompleted: false);
    await tester.pump(); // first frame → hold of 1500 − 200 = 1300 ms

    await tester.pump(const Duration(milliseconds: 1250));
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(find.text('INTRO'), findsOneWidget);
  });

  testWidgets('later launches: 0.8 s, then Home', (tester) async {
    await _pump(tester, onboardingCompleted: true);
    await tester.pump(); // hold of 800 − 200 = 600 ms

    await tester.pump(const Duration(milliseconds: 550));
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('slow startup: routes as soon as the app is ready',
      (tester) async {
    await _pump(
      tester,
      onboardingCompleted: true,
      elapsed: const Duration(seconds: 3),
    );
    await tester.pump(); // first frame → hold of 0 ms
    await tester.pump(const Duration(milliseconds: 1)); // fire the 0 ms timer
    await tester.pump();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('static artwork only: no text, no animation (FR-005)',
      (tester) async {
    await _pump(tester, onboardingCompleted: true);

    expect(find.byType(Text), findsNothing);
    expect(find.byType(Image), findsNWidgets(2));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('starts loading places and both shop lists (FR-028)',
      (tester) async {
    final shops = await _pump(tester, onboardingCompleted: true);
    await tester.pump();

    expect(shops.calls, unorderedEquals(ShopSection.values));
  });

  for (final (code, name) in [
    ('pl', 'Halal Mapa Polski'),
    ('en', 'Halal Map Poland'),
    ('ar', 'خريطة حلال بولندا'),
  ]) {
    testWidgets('$code: announced once as the app name (FR-010)',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, onboardingCompleted: true, locale: code);

      expect(find.bySemanticsLabel(name), findsOneWidget);
      handle.dispose();
    });
  }

  test('in-app artwork width equals the native launch image (FR-008)', () {
    final (width, _) = _pngSize('assets/splash/splash_composition.png');
    expect(kSplashCompositionWidth, width / 4);
  });

  test('artwork fits the smallest supported phone (FR-007)', () {
    final (width, height) = _pngSize('assets/splash/splash_composition.png');
    const smallest = Size(360, 640); // 16:9
    expect(kSplashCompositionWidth, lessThanOrEqualTo(smallest.width));
    expect(
      kSplashCompositionWidth * height / width,
      lessThanOrEqualTo(smallest.height),
    );
  });
}
