import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/core/places/presentation/category_style.dart';
import 'package:halal_map_polskie/features/map/presentation/pin_icons.dart';

void main() {
  testWidgets('draws one sharp pin per category, tip at the bottom (FR-005)',
      (tester) async {
    await tester.runAsync(() async {
      final icons = await renderPinIcons(2);
      expect(icons.keys, unorderedEquals(Category.values.map(pinIconName)));

      final codec = await ui.instantiateImageCodec(
        icons[pinIconName(Category.masjid)]!,
      );
      final image = (await codec.getNextFrame()).image;
      expect((image.width, image.height), (88, 100));

      final rgba = (await image.toByteData())!;
      int alpha(int x, int y) => rgba.getUint8((y * image.width + x) * 4 + 3);
      ui.Color pixel(int x, int y) {
        final i = (y * image.width + x) * 4;
        return ui.Color.fromARGB(
          rgba.getUint8(i + 3),
          rgba.getUint8(i),
          rgba.getUint8(i + 1),
          rgba.getUint8(i + 2),
        );
      }

      expect(alpha(0, 0), 0, reason: 'corners are transparent');
      expect(alpha(44, 94), 255, reason: 'the tip is drawn');
      expect(pixel(44, 74), Category.masjid.color);
    });
  });
}
