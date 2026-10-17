import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/env/env.dart';
import 'package:halal_map_polskie/core/links/open_external_link.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';
import 'package:halal_map_polskie/shared/widgets/tappable.dart';

/// The "accounts are coming soon" banner at the top of the Profile landing
/// (004-profile-screen FR-002): a flat plum card with a clock ring, a
/// "● Wkrótce" badge, a headline with an accent word, a subline, and a primary
/// "Notify me" button that opens the external form. Static since 006 (FR-017:
/// no gradient, glow or floating badge).
class ComingSoonBanner extends ConsumerWidget {
  const ComingSoonBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: HmpSpacing.screenH,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: HmpColors.plum800,
          borderRadius: BorderRadius.circular(24),
          boxShadow: HmpShadows.card,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ClockRing(),
              const SizedBox(height: 16),
              _Badge(label: l10n.comingSoonBadge),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: l10n.comingSoonHeadlineBefore),
                    TextSpan(
                      text: l10n.comingSoonHeadlineAccent,
                      style: const TextStyle(
                        color: HmpColors.sand400,
                      ),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontFamily: HmpFonts.ui,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  color: HmpColors.cream50,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.comingSoonSub,
                style: const TextStyle(
                  fontFamily: HmpFonts.ui,
                  fontSize: 12.5,
                  height: 1.4,
                  color: HmpColors.sand300,
                ),
              ),
              const SizedBox(height: 18),
              _NotifyButton(
                label: l10n.notifyButton,
                onTap: () => openExternalLink(context, ref, Env.suggestFormUrl),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClockRing extends StatelessWidget {
  const _ClockRing();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: HmpColors.sand400.withValues(alpha: 0.12),
        border: Border.all(
          color: HmpColors.sand400.withValues(alpha: 0.55),
          width: 2,
        ),
      ),
      child: const Icon(Icons.schedule, size: 26, color: HmpColors.sand400),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: HmpColors.sand400.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(HmpRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 7, color: HmpColors.sand400),
          const SizedBox(width: 7),
          Text(
            label,
            style: const TextStyle(
              fontFamily: HmpFonts.ui,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: HmpColors.sand400,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotifyButton extends StatelessWidget {
  const _NotifyButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      borderRadius: BorderRadius.circular(HmpRadii.button),
      onTap: onTap,
      semanticLabel: label,
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: HmpSpacing.buttonV),
        decoration: BoxDecoration(
          color: HmpColors.sand400,
          borderRadius: BorderRadius.circular(HmpRadii.button),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: HmpFonts.ui,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: HmpColors.plum900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.north_east, size: 16, color: HmpColors.plum900),
          ],
        ),
      ),
    );
  }
}
