# Changelog

All notable changes to Halal Mapa Polski are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased] — 1.1.0+6

Client feedback release (spec `specs/006-shops-and-rebrand/`, ADR-001).

### Added

- **E-sklepy tab** (replaces the empty "Dodaj" placeholder): the client's
  curated online shops in two sections, *Mięso halal* and *Odzież*, read
  live from two published Google Sheets in sheet order. Tapping a shop opens
  its website or Instagram outside the app; pull-to-refresh, offline cache,
  and a "Zaproponuj sklep" button (same form as "Zaproponuj miejsce").
- **Shops in Home search**: matching shops appear in an "E-sklepy" group
  below the place results; a one-line notice says when shops couldn't load.
- Localised app name under the home-screen icon and in the app switcher.

### Changed

- **The app is called "Halal Mapa Polski"** (English "Halal Map Poland",
  Arabic "خريطة حلال بولندا") everywhere it shows its name.
- **Splash**: the client's own loading-screen artwork, rendered from their
  design file, static, sharp on modern phones, and identical between the system launch screen and the
  app (Android 12+ starts with the plum background and the map mark). It
  stays up at least 1.5 s on first launch and 0.8 s afterwards.
- **New look**: one Helvetica-style typeface (TeX Gyre Heros) with Noto Sans
  Arabic for Arabic; the client's plum-brown and cream palette; flat surfaces.
  All text meets WCAG AA contrast.
- **Less decoration**: gradients, pattern overlays, glows, frosted glass,
  italic serif accents, uppercase label rows, entrance/stagger animations,
  floating and pulsing loops, and the shrink-on-press effect are gone.
  Pressing now shows the platform's own feedback (ripple on Android,
  highlight on iOS); loading placeholders pulse gently and stop under
  reduced motion. Layouts are unchanged.
- Map pins no longer drop in or pulse; a selected pin still lifts.
- Bottom-bar labels are 11 sp so every label fits on one line on small
  phones in Polish, English and Arabic.

### Removed

- The "Dodaj" tab and its "Wkrótce" placeholder (suggesting a place stays in
  Profile and About).
- Bundled fonts Plus Jakarta Sans, Lora, Amiri and JetBrains Mono.
