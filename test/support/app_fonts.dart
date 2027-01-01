import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the bundled app fonts into the test engine. Widget tests otherwise
/// render every glyph as a square, which makes text-width checks (e.g. "does
/// the tab label fit?") meaningless. Call from `setUpAll`.
Future<void> loadAppFonts() async {
  Future<ByteData> bytes(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());

  final heros = FontLoader('TeXGyreHeros')
    ..addFont(bytes('assets/fonts/TeXGyreHeros/texgyreheros-regular.otf'))
    ..addFont(bytes('assets/fonts/TeXGyreHeros/texgyreheros-bold.otf'));
  final arabic = FontLoader('NotoSansArabic')
    ..addFont(bytes('assets/fonts/NotoSansArabic/NotoSansArabic-Regular.ttf'))
    ..addFont(bytes('assets/fonts/NotoSansArabic/NotoSansArabic-Bold.ttf'));
  await Future.wait([heros.load(), arabic.load()]);
}
