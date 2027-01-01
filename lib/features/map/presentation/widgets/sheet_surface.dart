import 'package:flutter/material.dart';

import 'package:halal_map_polskie/core/theme/tokens.dart';

/// The background shared by the map's list sheet and place card: cream, with
/// rounded top corners and a soft shadow onto the map.
class SheetSurface extends StatelessWidget {
  const SheetSurface({required this.child, super.key});

  final Widget child;

  static const _radius =
      BorderRadius.vertical(top: Radius.circular(HmpRadii.sheetTop));

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: Color(0x332A2021),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Material(
        color: HmpColors.cream50,
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// The small bar that shows a sheet can be dragged.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0x332A2021),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
