import 'package:flutter/material.dart';

/// Lets a small pill be tapped anywhere in the full height it is given, not
/// just on the pill (44 dp targets, constitution-frontend §XI). [child] keeps
/// its own tap handling, press feedback and semantics.
class TallTapTarget extends StatelessWidget {
  const TallTapTarget({required this.onTap, required this.child, super.key});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: Center(widthFactor: 1, child: child),
    );
  }
}
