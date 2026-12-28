# Acknowledgements / Podziękowania

## PL | Podziękowania

Dziękujemy wszystkim współtwórcom projektu Halal Mapa Polski, członkom Kolektywu Polskich Muzułmanów za wsparcie organizacyjne i finansowe, osobom zaangażowanym w publikację aplikacji oraz wszystkim, którzy przyczynili się do jej rozwoju.

Szczególne podziękowania kierujemy do osób przekazujących informacje o miejscach znajdujących się na mapie oraz do społeczności wolnego i otwartego oprogramowania, dzięki której powstała aplikacja.

### Komponenty zewnętrzne

Aplikacja wykorzystuje biblioteki open-source, dane mapowe, kroje pisma i usługi zewnętrzne wymienione poniżej. Komponenty te zachowują własne licencje i warunki korzystania. Licencja GNU GPL projektu nie zastępuje ich odrębnych licencji.

- **MapLibre:** biblioteka do wyświetlania map w aplikacji, wraz z natywnym silnikiem mapowym.
- **MapTiler:** dostawca danych i zasobów kartograficznych wykorzystywanych do wyświetlania mapy.
- **OpenStreetMap:** źródło otwartych danych kartograficznych opracowanych przez społeczność OpenStreetMap.
- **OpenMapTiles:** schemat wektorowych danych mapowych wykorzystywany przez aplikację.
- **Mawaqit:** źródło czasów modlitw publikowanych dla poszczególnych meczetów.
- **Google:** Google Sheets służy do udostępniania listy miejsc. Aplikacja może również otwierać zewnętrzne odnośniki do Google Maps i Google Forms.
- **Flutter i Dart:** środowisko i język wykorzystywane do tworzenia aplikacji.

Informacje o licencjach bibliotek są dostępne w aplikacji w sekcji **O aplikacji → Licencje open-source**.

## EN | Acknowledgements

We thank everyone who has contributed to Halal Mapa Polski, the members of Kolektyw Polskich Muzułmanów (Polish Muslim Collective) for their organisational and financial support, those involved in publishing the app, and everyone who has helped develop it.

Special thanks go to the people who provide information about places included on the map, and to the free and open-source software community that has made this application possible.

### Third-party components

The application uses open-source libraries, map data, fonts and external services listed below. These components retain their respective licences and terms of use. The project's GNU GPL licence does not replace their individual licences.

- **MapLibre:** the mapping library used in the app, together with its native mapping engine.
- **MapTiler:** provider of map data and cartographic resources used to display the map.
- **OpenStreetMap:** source of open geographical data maintained by the OpenStreetMap community.
- **OpenMapTiles:** the vector map data schema used by the application.
- **Mawaqit:** source of prayer times published for individual mosques.
- **Google:** Google Sheets provides access to the place listing. The app may also open external links to Google Maps and Google Forms.
- **Flutter and Dart:** the framework and programming language used to develop the app.

Software library licence notices are available in the app under **About → Open-source licenses**.

---

## Map data and services / Dane mapowe i usługi

**[© MapTiler](https://www.maptiler.com/copyright/) · [© OpenStreetMap contributors](https://www.openstreetmap.org/copyright) · [© OpenMapTiles](https://openmaptiles.org/)**

| Component / Komponent | Licence or terms / Licencja lub warunki |
| --- | --- |
| MapLibre GL (Flutter) | [BSD-3-Clause](https://pub.dev/packages/maplibre_gl/versions/0.26.2/license) |
| MapLibre Native | [BSD-2-Clause and third-party notices](https://github.com/maplibre/maplibre-native) |
| MapTiler Cloud | [Cloud Terms and Conditions](https://www.maptiler.com/terms/cloud/) · [Map data licences](https://www.maptiler.com/copyright/) |
| OpenStreetMap data | [Open Database License (ODbL)](https://www.openstreetmap.org/copyright) |
| OpenMapTiles | [CC BY 4.0 (schema) / BSD (implementation)](https://openmaptiles.org/docs/schema/) |
| Mawaqit | [Mawaqit website](https://mawaqit.net/) |
| Google services | [Google Terms of Service](https://policies.google.com/terms) |

## Fonts / Kroje pisma

The following font families are bundled with the application under the [SIL Open Font License, Version 1.1](https://openfontlicense.org/open-font-license-official-text/).

Poniższe kroje pisma są dołączone do aplikacji na warunkach [SIL Open Font License, wersja 1.1](https://openfontlicense.org/open-font-license-official-text/).

| Font / Krój pisma | Copyright / Prawa autorskie |
| --- | --- |
| [Amiri](https://github.com/aliftype/amiri) | Copyright 2010-2022 The Amiri Project Authors (https://github.com/aliftype/amiri). |
| [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) | Copyright 2020 The JetBrains Mono Project Authors (https://github.com/JetBrains/JetBrainsMono) |
| [Lora](https://github.com/cyrealtype/Lora-Cyrillic) | Copyright 2011 The Lora Project Authors (https://github.com/cyrealtype/Lora-Cyrillic), with Reserved Font Name "Lora". |
| [Plus Jakarta Sans](https://github.com/tokotype/PlusJakartaSans) | Copyright 2020 The Plus Jakarta Sans Project Authors (https://github.com/tokotype/PlusJakartaSans) |

Map labels also use Noto Sans glyphs supplied by the map service.

Etykiety na mapie wykorzystują również glify kroju Noto Sans dostarczane przez usługę mapową.

## Main open-source libraries / Główne biblioteki open-source

The following list identifies the direct application dependencies in version 1.0.0. For individual licence notices, see the in-app licence page and the linked package documentation. This list is not an exhaustive inventory of transitive or native dependencies.

Poniższa lista obejmuje bezpośrednie zależności aplikacji w wersji 1.0.0. Informacje o poszczególnych licencjach znajdują się w aplikacji oraz w dokumentacji pakietów. Lista nie jest pełnym wykazem zależności pośrednich ani natywnych.

| Package / Pakiet | Version / Wersja |
| --- | --- |
| [csv](https://pub.dev/packages/csv/versions/8.0.0/license) | 8.0.0 |
| [cupertino_icons](https://pub.dev/packages/cupertino_icons/versions/1.0.9/license) | 1.0.9 |
| [dio](https://pub.dev/packages/dio/versions/5.11.0/license) | 5.11.0 |
| [flutter](https://flutter.dev/) | Flutter SDK |
| [flutter_compass](https://pub.dev/packages/flutter_compass/versions/0.8.1/license) | 0.8.1 |
| [flutter_localizations](https://flutter.dev/) | Flutter SDK |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod/versions/3.4.2/license) | 3.4.2 |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage/versions/11.0.0/license) | 11.0.0 |
| [geolocator](https://pub.dev/packages/geolocator/versions/14.0.3/license) | 14.0.3 |
| [go_router](https://pub.dev/packages/go_router/versions/17.5.0/license) | 17.5.0 |
| [intl](https://pub.dev/packages/intl/versions/0.20.2/license) | 0.20.2 |
| [maplibre_gl](https://pub.dev/packages/maplibre_gl/versions/0.26.2/license) | 0.26.2 |
| [permission_handler](https://pub.dev/packages/permission_handler/versions/13.0.1/license) | 13.0.1 |
| [shared_preferences](https://pub.dev/packages/shared_preferences/versions/2.5.5/license) | 2.5.5 |
| [url_launcher](https://pub.dev/packages/url_launcher/versions/6.3.2/license) | 6.3.2 |

## Visual materials / Materiały wizualne

Some visual materials used in the application incorporate third-party content obtained through Canva and/or Depositphotos. These elements remain subject to their applicable licences and the rights of their creators or licensors. This acknowledgement does not grant rights to extract, reuse or redistribute third-party stock content separately from the licensed design.

Niektóre materiały wizualne wykorzystywane w aplikacji zawierają elementy pochodzące z Canva i/lub Depositphotos. Elementy te pozostają objęte właściwymi licencjami i prawami ich twórców lub licencjodawców. Niniejsze podziękowania nie udzielają praw do wyodrębniania, ponownego wykorzystywania ani rozpowszechniania zasobów stockowych niezależnie od licencjonowanego projektu.

- [Canva Content License Agreement](https://www.canva.com/policies/content-license-agreement/)
- [Depositphotos licence information](https://depositphotos.com/license.html)

---

[Copyright / Prawa autorskie](https://github.com/KolektywPolskichMuzulmanow/HalalMapaPolski/blob/main/public/copyright.md)
