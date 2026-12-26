import 'package:flutter/material.dart';

import 'package:halal_map_polskie/core/places/domain/category.dart';
import 'package:halal_map_polskie/core/places/presentation/category_style.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';

/// A category's white icon on a rounded square of its colour.
class CategoryTile extends StatelessWidget {
  const CategoryTile({required this.category, this.size = 44, super.key});

  final Category category;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: category.color,
        borderRadius: BorderRadius.circular(HmpRadii.iconSm),
      ),
      child: Icon(category.icon, size: size * 0.5, color: HmpColors.cream50),
    );
  }
}
