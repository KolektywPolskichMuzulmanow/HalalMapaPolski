import 'package:flutter/material.dart';

import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

import '../../../../core/theme/tokens.dart';

/// Onboard 1 · Find — discovery framing.
class OnboardFindScreen extends StatefulWidget {
  const OnboardFindScreen({super.key});

  @override
  State<OnboardFindScreen> createState() => _OnboardFindScreenState();
}

class _OnboardFindScreenState extends State<OnboardFindScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HmpSpacing.screenH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),

          // Hero — scales in with the first wave.
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: HmpColors.cream100,
                borderRadius: BorderRadius.circular(HmpRadii.card),
              ),
              child: const Stack(
                children: [
                  Positioned(
                    top: 40,
                    left: 50,
                    child: _PinDot(color: HmpColors.catRest),
                  ),
                  Positioned(
                    top: 90,
                    right: 60,
                    child: _PinDot(color: HmpColors.catMosque),
                  ),
                  Positioned(
                    left: 80,
                    bottom: 80,
                    child: _PinDot(color: HmpColors.catGroc),
                  ),
                  Positioned(
                    right: 50,
                    bottom: 50,
                    child: _PinDot(color: HmpColors.catShop),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Headline cascades up after the hero.
          Text(
            l10n.onboardingFindTitle,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),

          Text(
            l10n.onboardingFindSubtitle,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}

class _PinDot extends StatelessWidget {
  const _PinDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: HmpColors.cream50, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: HmpColors.plum950.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
    );
  }
}
