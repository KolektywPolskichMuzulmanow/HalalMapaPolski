# Changelog

All notable changes to Halal Mapa Polski are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased] — after 1.0.0+7

### Added

- **Map credits**: the MapTiler logo and the MapTiler and OpenStreetMap links
  are always visible at the bottom left of the map. They replace the (i)
  button.
- About: links to the copyright notice, the source code and the
  acknowledgements.
- Privacy policy, terms, copyright notice and acknowledgements in `public/`,
  and the GPL-3.0 licence.

### Changed

- The place form, website, privacy policy and terms links open their real
  pages instead of placeholders.
- The copyright line in About names the Kolektyw Polskich Muzułmanów.

### Removed

- The "Accounts are on the way" banner and its "Notify me" button in Profile.
- Unused camera, photo library and notification permission code, and the
  camera and photo texts on iOS.

## [Unreleased] — 1.0.0+7

Map redesign (spec `specs/007-map-redesign/`).

### Changed

- **Clearer map**: main roads, side streets and motorways differ in width and
  colour, and streets, districts, towns and stations are labelled.
- **More map**: a slim bar at the bottom instead of the fixed row of cards,
  and only category chips in the row under the search bar.
- **One bottom sheet** you can drag to slim, half or full height. It lists the
  places on screen first, then all the others, and replaces the Mapa/Lista
  switch and the separate list.
- **One place card** when you tap a pin, a list row or a search result, with
  Navigate, Save and Details. The map moves so the place stays visible.
- Pins, clusters and the location dot are part of the map itself. Pins show
  white icons instead of emoji.
- Map search shows up to 50 results instead of 8.

### Fixed

- The map can be dragged when the drag starts on a pin or a cluster.
- Status bar icons are readable on the map.
- The map opens on your area when your location is already known, not on
  Warsaw. Outside Poland it opens on Warsaw.
- Without a location the list's sort says "Alfabetycznie", which is what it
  does, instead of "Najbliższe".
- On iPhone the app no longer crashes at random while a map is on screen
  (`maplibre_gl` 0.26.2 bug).

### Removed

- The Android app no longer lists camera, photo and notification permissions.
  Nothing in it used them, and Google Play restricts the photo one.

### Requirements

- iPhones need iOS 15.5 or newer (was iOS 13), because of `maplibre_gl` 0.28.

## [Unreleased] — 1.0.0+6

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
