# Splash artwork (PLACEHOLDER)

These three images are **placeholders** cut from the 1238 × 2200 render of the client's Canva
design (`specs/006-shops-and-rebrand/design/client-loading-screen.png`). They are not sharp
enough for high-density phones. Replace them with the client's hi-res exports
(research R4, task T078), then regenerate the native launch screens:

```bash
dart run flutter_native_splash:create
```

| File | Content | Required size |
|---|---|---|
| `splash_background.png` | floral plum pattern only | ≥ 1440 × 3200 from the client (stored smaller, see below) |
| `splash_composition.png` | title + map/shahada/pin + Kolektyw mark, transparent, **map centre = image centre** | 1200 px wide (= `kSplashCompositionWidth` 300 × 4) |
| `android12_mark.png` | map + pin only, transparent, art inside the central 768 px circle | 1152 × 1152 |

If the composition width changes, update `kSplashCompositionWidth` in
`lib/features/auth/presentation/screens/splash_screen.dart` to `width / 4`.

## Size budget (NFR-003: release bundle ≤ +3 MB over 1.0.0+5)

Each image ships several times: in-app, plus the native copies the generator makes per screen
density. With these placeholders the bundle is **+2.30 MB**, which leaves about 0.7 MB for the
real exports (`specs/006-shops-and-rebrand/checklists/verification.md`, T077). Before committing
new exports:

- composition and Android 12 mark: transparent everywhere outside the artwork (no baked-in
  floral pattern; the background layer supplies it);
- background: reduce to a 48-colour palette PNG (the pattern is low-contrast, so this is not
  visible). The placeholder is 810 × 1800, about 0.63 MB;
- don't add `*_dark` keys to `flutter_native_splash.yaml`: the app is light-only, and night
  copies double the cost;
- rebuild with `flutter build appbundle --release` and compare against the 1.0.0+5 bundle.
