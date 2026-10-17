# Splash artwork

All three images are rendered from the client's Canva PDF "Loading screen - aplikacja"
(owner decision 2026-10-17; reference render: `specs/006-shops-and-rebrand/design/client-loading-screen.png`).
After changing any of them, regenerate the native launch screens:

```bash
dart run flutter_native_splash:create
```

| File | Content | Size |
|---|---|---|
| `splash_background.png` | plum gradient + floral pattern only, extended from the design's 9:16 to 9:20 | 1080 × 2400, 48-colour palette |
| `splash_composition.png` | title + map/shahada/pin + Kolektyw mark, transparent, **map centre = image centre** | 1200 × 1435 (= `kSplashCompositionWidth` 300 × 4) |
| `android12_mark.png` | map + pin only, transparent, art inside the central 768 px circle | 1152 × 1152 |

If the composition width changes, update `kSplashCompositionWidth` in
`lib/features/auth/presentation/screens/splash_screen.dart` to `width / 4`.

## How they are made

The PDF page (810 × 1440 pt) has two layers in its content stream:

- **background**: a white rect, a horizontal plum gradient (pattern `/P4`), and the floral tiles
  (form `/X18`, vector, 10 % opacity, 360 pt tile period);
- **foreground**: everything after `/X18`: map picture, shahada, pin and crescent, Kolektyw logo,
  title text.

Rendering each layer on its own (PyMuPDF, a throwaway script kept outside the repo) gives:

- **composition**: the foreground on transparent, rendered at 3× and downscaled to 1200 px wide.
  Crop window: the full page width, 195.05–1163.78 pt from the top.
- **background**: the background layer with one more tile row, giving a 810 × 1800 pt page, so
  the native layer (which stretches the background to the screen) matches the in-app layer
  (which crops to cover) on 9:20 phones.
- **Android 12 mark**: the map-and-pin part of the foreground, scaled to fit the 768 px circle.

The title, pin and pattern are vector, so they are sharp at any density. The map picture is a
600 × 600 px bitmap inside the PDF (about 3× phone density at this size), so on the densest
screens it is very slightly soft. A transparent PNG of the map from the client (≥ 1200 px wide)
would fix that; nothing else needs replacing.

## Size budget (NFR-003: release bundle ≤ +3 MB over 1.0.0+5)

Each image ships several times: in-app, plus the native copies the generator makes per screen
density. With these images the bundle is **+2.27 MB**
(`specs/006-shops-and-rebrand/checklists/verification.md`, T077). To stay within budget:

- keep the composition and Android 12 mark transparent outside the artwork (the background
  layer supplies the pattern);
- keep the background a 48-colour palette PNG (the pattern is low-contrast, so this is not
  visible);
- don't add `*_dark` keys to `flutter_native_splash.yaml`: the app is light-only, and night
  copies double the cost;
- after any change, rebuild with `flutter build appbundle --release` and compare against the
  1.0.0+5 bundle.
