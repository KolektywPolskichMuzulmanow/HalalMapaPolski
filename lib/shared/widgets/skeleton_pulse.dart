import 'package:flutter/material.dart';

/// Placeholder content that gently pulses its opacity while data loads.
///
/// Replaces the old gradient shimmer sweep (006 FR-018). When the OS asks for
/// reduced motion the child is shown static at full opacity and no ticker runs.
class SkeletonPulse extends StatefulWidget {
  const SkeletonPulse({required this.child, super.key});

  /// Flat placeholder shapes (e.g. `sand200` boxes).
  final Widget child;

  static const period = Duration(milliseconds: 1200);
  static const minOpacity = 0.55;

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: SkeletonPulse.period);
  late final Animation<double> _opacity = Tween<double>(
    begin: 1,
    end: SkeletonPulse.minOpacity,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}
