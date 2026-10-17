import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/core/places/presentation/category_style.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';

/// Custom teardrop map marker. When [selected] it lifts to 1.18× (250 ms) —
/// the only pin motion left: it communicates state (006 FR-018). The old
/// drop-in stagger and pulse ring were decorative and are gone (FR-017).
class MapPin extends StatelessWidget {
  const MapPin({
    required this.category,
    this.size = 36,
    this.selected = false,
    super.key,
  });

  final Category category;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.18 : 1.0,
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: _teardrop(),
    );
  }

  Widget _teardrop() {
    return Transform.rotate(
      angle: -math.pi / 4,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: category.color,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(50),
            topRight: Radius.circular(50),
            bottomRight: Radius.circular(50),
            bottomLeft: Radius.circular(4),
          ),
          border: Border.all(color: HmpColors.cream50, width: 2.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x592A2021),
              blurRadius: 10,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Text(
              category.glyph,
              style: TextStyle(fontSize: size * 0.44),
            ),
          ),
        ),
      ),
    );
  }
}
