# Splash artwork

The launch images use the project’s Canva design. After changing any of them, regenerate the native launch screens:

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
