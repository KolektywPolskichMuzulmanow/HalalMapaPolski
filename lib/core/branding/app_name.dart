import 'package:flutter/widgets.dart';

import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

/// The app's name for a *system* locale: "Halal Mapa Polski" (pl),
/// "Halal Map Poland" (en), "خريطة حلال بولندا" (ar). Any other language falls
/// back to Polish, the primary locale (006 FR-002, spec FA-2).
///
/// Read from the ARB `appTitle`, so the in-app name and the OS-level name
/// (Android recents) never drift apart.
String appNameFor(Locale locale) {
  final supported = AppLocalizations.supportedLocales
      .any((l) => l.languageCode == locale.languageCode);
  return lookupAppLocalizations(
    supported ? Locale(locale.languageCode) : const Locale('pl'),
  ).appTitle;
}
