import 'package:flutter/material.dart';

import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/shared/widgets/skeleton_pulse.dart';

/// Loading placeholder shaped like a [ShopRow] (006 FR-018/FR-029).
class ShopRowSkeleton extends StatelessWidget {
  const ShopRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SkeletonPulse(
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: HmpSpacing.screenH,
            vertical: 14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Bar(widthFactor: 0.55, height: 14),
              SizedBox(height: 8),
              _Bar(widthFactor: 0.9, height: 10),
              SizedBox(height: 8),
              _Bar(widthFactor: 0.3, height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: HmpColors.sand200,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
