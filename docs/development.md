# Development notes

## Features

The app opens with a splash screen and onboarding, followed by five tabs.

- **Strona** shows nearby places, search results and the next prayer time.
- **Mapa** displays places on a map with filters and a draggable list.
- **E-sklepy** lists online shops for halal meat and clothing.
- **Zapisane** stores bookmarked places on the device.
- **Profil** includes language settings, the Qibla compass and project information.

The app reads three public Google Sheets as CSV files. It supports Polish, English and Arabic and uses a light theme.

## Tech stack

Flutter (stable, Dart ≥ 3.5) · Riverpod (`flutter_riverpod`) · `go_router` · `maplibre_gl` (custom warm cream style) · `geolocator` + `permission_handler` · `dio` + `csv` (Google-Sheet place source) · `flutter_secure_storage` + `shared_preferences` · `intl` + ARB (pl / en / ar with RTL) · `url_launcher`.

## Getting started

Platform folders (`android/`, `ios/`), launcher icons, splash screens, fonts, and all platform permission config are **already committed** — a normal clone needs only:

```bash
flutter pub get          # resolve dependencies
flutter gen-l10n         # generate lib/l10n/generated/app_localizations.dart from the ARB files
flutter analyze          # must be clean
flutter run              # debug on a connected device / emulator
```

The app runs without a MapTiler key — the map falls back gracefully — but the custom basemap renders fully only when a key is supplied (see below).

> Rebuilding platform folders from scratch is only needed if `android/`/`ios/` are ever deleted. In that case run `flutter create . --project-name halal_map_polskie --org pl.halalmap --platforms=android,ios --no-pub`, then re-apply the permission/app-id/SDK edits (location only; `applicationId pl.kolektywmuzulmanow.halalmapapolski` (the store identity — iOS bundle id is the same value); `minSdk`/`targetSdk` follow Flutter's defaults, but `compileSdk` is pinned to `maxOf(flutter.compileSdkVersion, 37)` — required by `flutter_secure_storage` 11 and `permission_handler` 13; iOS `Info.plist` usage strings + `CFBundleLocalizations` pl/en/ar; `platform :ios, '15.5'` and `IPHONEOS_DEPLOYMENT_TARGET = 15.5`, required by `maplibre_gl` 0.28).

## Environment variables (`--dart-define`)

All keys are read in `lib/core/env/env.dart` (plus `lib/core/places/data/places_config.dart` and `lib/core/shops/data/shops_config.dart`). Defaults make the app runnable with no flags; override per build.

| Key | Purpose | Default |
|---|---|---|
| `MAP_TILES_KEY` | MapTiler tiles key, substituted into the custom style's `{key}` placeholder. **Never committed.** | *(empty — basemap degrades)* |
| `MAP_STYLE_URL_LIGHT` | MapLibre style URL (light) | `asset://assets/map_styles/halalmap-light.json` |
| `MAP_STYLE_URL_DARK` | MapLibre style URL (dark) | `asset://assets/map_styles/halalmap-dark.json` |
| `PLACES_SHEET_ID` | Published Google-Sheet id for the launch place list (not secret) | `1z2UpkDUv7VoDsCbzsBm1fXq7UODZe3iHXj2988G_dms` |
| `MEAT_SHOPS_SHEET_ID` | Published Google-Sheet id for the E-sklepy halal-meat list (not secret) | `1Jp0nfedALOUyeFMQnkiKbL4zltHv31ZoIsih_Af-dUM` |
| `CLOTHING_SHOPS_SHEET_ID` | Published Google-Sheet id for the E-sklepy clothing list (not secret) | `1QLIQCSvU69s-cOG0IyROi0FSHA8MHvewYvHZe-fK9T8` |
| `API_BASE_URL` | Backend base URL (future) | `http://localhost:8080` |
| `SENTRY_DSN` | Crash reporter (opt-in; empty = disabled) | *(empty)* |
| `SUGGEST_FORM_URL` | "Suggest a place" / "Suggest a shop" form | the Kolektyw's Google Form, see `env.dart` |
| `WEBSITE_URL` | Profile → website link | `https://kolektywpolskichmuzulmanow.com/` |
| `PRIVACY_URL` | Profile → privacy policy link | `public/privacy-policy.md` in the public repository |
| `TERMS_URL` | Profile → terms link | `public/terms.md` in the public repository |
| `COPYRIGHT_URL` | About → copyright link | `public/copyright.md` in the public repository |
| `SOURCE_CODE_URL` | About → source code link | `https://github.com/KolektywPolskichMuzulmanow/HalalMapaPolski` |
| `ACKNOWLEDGEMENTS_URL` | About → acknowledgements link | `public/acknowledgements.md` in the public repository |

```bash
flutter run \
  --dart-define=MAP_TILES_KEY=your_maptiler_key \
  --dart-define=API_BASE_URL=https://api.halalmap.pl
```

For local development, put your keys in `dart_define.local.json` (gitignored — never commit it) and run:

```bash
flutter run --dart-define-from-file=dart_define.local.json
```

```json
{ "MAP_TILES_KEY": "your_maptiler_key" }
```

## Testing

```bash
flutter test                    # unit + widget (test/)
flutter test integration_test/  # end-to-end flows on a device/emulator
flutter analyze && dart format . # quality gate before commit
```

Integration suites cover the app smoke boot plus the home, map, and profile flows (`integration_test/`).

## Continuous integration

The Codemagic workflow runs analysis and unit and widget tests on pull requests when enabled. Use Flutter 3.47.7 for release builds with the current Android toolchain. Configure your own signing credentials locally.

## Fonts

Two families are bundled (`assets/fonts/`, declared in `pubspec.yaml`), regular (400) and bold (700) only: **TeX Gyre Heros** (a free Helvetica clone, GUST Font License) for all Latin text and **Noto Sans Arabic** (SIL OFL) for Arabic. Their licences ship in the same folders and appear on the in-app licences page.

Native launch screens are generated by `flutter_native_splash` (a dev_dependency) from `assets/splash/*` and `flutter_native_splash.yaml`:

```bash
dart run flutter_native_splash:create
```

The in-app `SplashScreen` draws the same artwork; keep `kSplashCompositionWidth` equal to the composition image width ÷ 4 (a test enforces it). The images are rendered from the project’s Canva design (`assets/splash/README.md`).

## Project structure

```
lib/
├── main.dart, app.dart          # entry point + root widget / ProviderScope
├── core/                        # cross-cutting: theme, map, location, places,
│                                #   prayer_times, routing, env, links, storage, …
├── features/                    # auth (onboarding), home, map, profile,
│                                #   shops, saved, places
├── shared/widgets/              # reused widgets
└── l10n/                        # app_pl.arb (source of truth), app_en.arb, app_ar.arb
test/                            # mirrors lib/ — unit + widget tests
integration_test/                # end-to-end flows
```

Feature-first layout with `data/` `domain/` `presentation/` sub-layers per feature when complexity warrants.
