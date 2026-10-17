import 'package:flutter/material.dart';

/// A tappable surface with the platform's standard press feedback (006
/// FR-018): ripple on Android, a plain highlight on iOS (configured in
/// `AppTheme`). Replaces the old shrink-on-press animation.
///
/// The ink is painted on a transparent [Material] *behind* [child], so a
/// child with an opaque background should paint it with [Ink] (not
/// `Container`) for the feedback to show. Buttons nested inside [child] keep
/// their own taps. [borderRadius] shapes the ink to match the child.
class Tappable extends StatelessWidget {
  const Tappable({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: child,
        ),
      ),
    );
  }
}
