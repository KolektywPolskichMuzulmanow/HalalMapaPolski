import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/core/places/presentation/category_style.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';

/// Image name of a category's pin.
String pinIconName(Category category) => 'hmp-pin-${category.name}';

/// Draws one pin image per category for the map engine: a teardrop in the
/// category colour, white border and white icon, tip at the bottom edge
/// (007 FR-005). [pixelRatio] is the device's, so pins stay sharp.
Future<Map<String, Uint8List>> renderPinIcons(double pixelRatio) async => {
      for (final c in Category.values)
        pinIconName(c): await _renderPin(c, pixelRatio),
    };

/// Wider and taller than the visible drop, which makes it easier to tap.
const Size _size = Size(44, 50);
const Offset _center = Offset(22, 20);
const double _radius = 16.5;
const Offset _tip = Offset(22, 48);

Future<Uint8List> _renderPin(Category category, double pixelRatio) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(pixelRatio);
  final drop = _teardrop();

  canvas
    ..drawPath(
      drop.shift(const Offset(0, 1.5)),
      Paint()
        ..color = HmpColors.plum950.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    )
    ..drawPath(drop, Paint()..color = category.color)
    ..drawPath(
      drop,
      Paint()
        ..color = HmpColors.cream50
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );

  final icon = category.icon;
  final glyph = TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: 19,
        color: HmpColors.cream50,
      ),
    ),
  )..layout();
  glyph.paint(canvas, _center - Offset(glyph.width / 2, glyph.height / 2));
  glyph.dispose();

  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (_size.width * pixelRatio).round(),
    (_size.height * pixelRatio).round(),
  );
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// A circle joined to [_tip] by its two tangents.
Path _teardrop() {
  // Angle at the centre between "straight down" and each tangent point.
  final half = math.acos(_radius / (_tip.dy - _center.dy));
  const down = math.pi / 2;
  return Path()
    ..moveTo(_tip.dx, _tip.dy)
    ..arcTo(
      Rect.fromCircle(center: _center, radius: _radius),
      down + half,
      2 * math.pi - 2 * half,
      false,
    )
    ..close();
}
