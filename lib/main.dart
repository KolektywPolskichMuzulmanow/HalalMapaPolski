import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/startup/launch_clock.dart';
import 'core/storage/prefs_provider.dart';
import 'features/auth/domain/onboarding_state.dart';
import 'features/auth/presentation/state/locale_notifier.dart';
import 'features/auth/presentation/state/onboarding_notifier.dart';

Future<void> main() async {
  // First statement: the splash minimum hold is measured from here (006 FR-009).
  final launchStopwatch = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();

  // Read persisted preferences synchronously before the first frame so the
  // router and locale start in the correct state without a flicker.
  const storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  final storedLocale = await storage.read(key: LocaleNotifier.storageKey);
  final storedCompletedAt = await storage.read(key: 'onboarding_completed_at');

  // Non-sensitive prefs (bookmarks, places cache) — loaded once and injected
  // so feature code reads them synchronously.
  final prefs = await SharedPreferences.getInstance();

  final initialLocale = storedLocale != null
      ? AppLocale.fromCode(storedLocale)
      : _systemLocaleOrPolish();

  runApp(
    ProviderScope(
      overrides: [
        initialLocaleProvider.overrideWithValue(initialLocale),
        initialOnboardingCompletedProvider
            .overrideWithValue(storedCompletedAt != null),
        sharedPreferencesProvider.overrideWithValue(prefs),
        launchElapsedProvider.overrideWithValue(() => launchStopwatch.elapsed),
      ],
      child: const App(),
    ),
  );
}

/// The bundled fonts' licences must ship with the app and appear on the
/// open-source licences page (006 FR-013).
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['TeX Gyre Heros'],
      await rootBundle.loadString(
        'assets/fonts/TeXGyreHeros/GUST-FONT-LICENSE.txt',
      ),
    );
    yield LicenseEntryWithLineBreaks(
      const ['Noto Sans Arabic'],
      await rootBundle.loadString('assets/fonts/NotoSansArabic/OFL.txt'),
    );
  });
}

AppLocale _systemLocaleOrPolish() {
  final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return AppLocale.fromCode(code);
}
