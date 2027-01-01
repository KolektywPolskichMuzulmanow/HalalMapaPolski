# Halal Mapa Polski

## Description / Opis

**EN**

Halal Mapa Polski is a free and open-source mobile app that lets users find places related to Islam in Poland.
It is not always easy to find these places around you, and many places in Poland do not advertise catering to Muslims (or being halal) online or on Google Maps.
This app intends to list these places by gathering information from users, who can propose a new place to be added, and from contributors from Kolektyw Polskich Muzułmanów (collective of Polish Muslims), who created this project.

**PL**

Halal Mapa Polski to aplikacja mobilna, będąca wolnym i otwartym oprogramowaniem, umożliwiająca użytkownikom znalezienie miejsc związanych z islamem w Polsce.
Nie zawsze jest łatwo znaleźć takie miejsca wokół siebie. Wiele miejsc nie reklamuje się jako miejsca dla muzułmanów (bądź będące halal) w internecie lub na mapach Google.
Aplikacja ma na celu zbudowanie listy takich miejsc poprzez zbieranie informacji od użytkowników, którzy mogą zaproponować nowe miejsce oraz od członków Kolektywu Polskich Muzułmanów, którzy założyli ten projekt.

## Installation / Instalacja

iOS:

[![Download on the App Store](https://developer.apple.com/assets/elements/badges/download-on-the-app-store.svg)](https://apps.apple.com/app/id6756282374)

Android:

[![Get it on Google Play](https://upload.wikimedia.org/wikipedia/commons/7/78/Google_Play_Store_badge_EN.svg)](https://play.google.com/store/apps/details?id=pl.kolektywmuzulmanow.halalmapapolski)

## What's new in version 1.0.0 / Co nowego w wersji 1.0.0

**EN**

We rebuilt Halal Mapa Polski in Flutter for Android and iOS. The new version is available in Polish, English and Arabic.

You can switch between the map and a list of places, filter by category and save your favourite places. Each place has its own page with details and directions. You can also check prayer times for selected mosques and use the Qibla compass.

**PL**

Nową wersję Halal Mapy Polski na Androida i iOS stworzyliśmy od podstaw we Flutterze. Aplikacja jest dostępna po polsku, angielsku i arabsku.

Możesz przełączać się między mapą a listą miejsc, filtrować je według kategorii i zapisywać ulubione miejsca. Na stronie każdego miejsca znajdziesz szczegółowe informacje i odnośnik do nawigacji. Możesz też sprawdzić godziny modlitw w wybranych meczetach i wyznaczyć kierunek modlitwy za pomocą kompasu.

## Contributing / współtworzenie

**EN**

We welcome contributions in various forms, including:
1. Reporting issues in the issues tab
2. Adding new places using this Google Forms [link](https://docs.google.com/forms/d/e/1FAIpQLSfo_VYwGFPhDV0q1kwJXcy9lhJFMgnCq4c7p-9bv50IPse9qg/viewform)
3. Contributing to the code

We are very thankful for all contributions!

**PL**

Chętnie przyjmiemy wsparcie w różnej postaci:
1. Raportowanie problemów w sekcji "issues"
2. Dodawanie nowych miejsc przez formularz Google pod tym [linkiem](https://docs.google.com/forms/d/e/1FAIpQLSfo_VYwGFPhDV0q1kwJXcy9lhJFMgnCq4c7p-9bv50IPse9qg/viewform)
3. Współtworzenie kodu

Za każdą pomoc dziękujemy!

## Development

The app uses Flutter and Dart for Android and iOS. Maps are rendered with MapLibre using MapTiler tiles. Place listings are loaded from a published Google Sheet.

Prerequisites:
1. Flutter 3.47.7 (the version our release builds use)
2. Android SDK and an Android device or emulator, or Xcode on macOS and an iOS device or simulator
3. Your own MapTiler API key to display the map

Setup after cloning the repository:

1. Install the dependencies and generate the translations from the repository root

```
flutter pub get
flutter gen-l10n
```

2. Run the app on a connected device or emulator, replacing `YOUR_MAPTILER_KEY` with your own key. Do not commit your key to the repository.

```
flutter run --dart-define=MAP_TILES_KEY=YOUR_MAPTILER_KEY
```

3. Run static analysis and tests

```
flutter analyze
flutter test
```

How to build:

```
flutter build appbundle --release --dart-define=MAP_TILES_KEY=YOUR_MAPTILER_KEY
flutter build ipa --release --dart-define=MAP_TILES_KEY=YOUR_MAPTILER_KEY
```

Release builds require signing credentials. The iOS build requires macOS and Xcode. The public [Codemagic workflow](codemagic.yaml) runs analysis and tests only. The release builds use Flutter 3.47.7.

Build variables, fonts, splash screens and project structure are described in [docs/development.md](docs/development.md).

## Acknowledgements / Podziękowania

**EN**

We would like to thank all the contributors to the project. Kolektyw Polskich Muzułmanów (Polish Muslims Collective) for fundraising for costs of publishing the project. Individual members for contributions and support.
Member who took publishing under their name on the app stores. As well as contributors to the code.

Special thanks to all the people providing information about places we list in the app.

Moreover, we would like to thank all the free and open-source developers for creating software and infrastructure allowing us to create this app.
For third-party acknowledgments, see the appropriate section of the app or [here](public/acknowledgements.md)

**PL**

Chcielibyśmy podziękować wszystkim współtwórcom projektu. Kolektywowi Polskich Muzułmanów za zebranie środków na publikacje projektu. Indywidualnym członkom za wsparcie i pomoc.
Członkowi, który użyczył swojego imienia w celu dystrybucji projektu. Oraz wszystkim współtwórcom kodu.

Specjalne podziękowania wszystkim osobom, które przekazały informacje o miejscach wylistowanych w aplikacji.

Dodatkowo chcielibyśmy podziękować całej społeczności wolnego i otwartego oprogramowania za tworzenie oprogramowania i infrastruktury umożliwiającej nam zrobienie tej aplikacji.
Informacje o komponentach tworzonych przez inne osoby można znaleźć w odpowiedniej sekcji aplikacji, bądź [tutaj](public/acknowledgements.md)

## Copyright

**EN**

Halal Mapa Polski — v1.0.0
Copyright © 2025-2026 Kolektyw Polskich Muzułmanów

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program. If not, see https://www.gnu.org/licenses/.

See [Copyright](public/copyright.md) for details on the project’s visual identity and [Acknowledgements](public/acknowledgements.md) for third-party artwork, fonts, map data and software licences.

**PL**

Halal Mapa Polski — v1.0.0
Copyright © 2025-2026 Kolektyw Polskich Muzułmanów

Ten program jest wolnym oprogramowaniem: możesz go rozprowadzać dalej i/lub modyfikować
na warunkach Powszechnej Licencji Publicznej GNU, wydanej przez Free Software Foundation,
w wersji 3 tej Licencji lub (według twojego wyboru) dowolnej późniejszej wersji.

Ten program jest rozpowszechniany z nadzieją, że będzie użyteczny,
ale BEZ JAKIEJKOLWIEK GWARANCJI; nawet bez domniemanej gwarancji
PRZYDATNOŚCI HANDLOWEJ albo PRZYDATNOŚCI DO OKREŚLONEGO CELU.
Więcej szczegółów znajdziesz w Powszechnej Licencji Publicznej GNU.

Kopia Powszechnej Licencji Publicznej GNU powinna być dołączona do tego programu.
Jeśli nie, zobacz: https://www.gnu.org/licenses/

Informacje o identyfikacji wizualnej projektu znajdziesz w sekcji [Prawa autorskie](public/copyright.md), a informacje o grafikach, krojach pisma, danych mapowych i licencjach oprogramowania innych autorów w sekcji [Podziękowania](public/acknowledgements.md).
