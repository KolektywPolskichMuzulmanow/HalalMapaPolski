import 'package:flutter/material.dart';

import 'package:halal_map_polskie/core/links/external_link_launcher.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

/// About-screen identity card (004-profile-screen FR-013): a card with the
/// map-pin tile, the app name, a version line, and the mission paragraph.
/// Static — the ambient glow was removed in 006 (FR-017).
class AppMarkCard extends StatelessWidget {
  const AppMarkCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: HmpSpacing.screenH,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: HmpColors.cream50,
          borderRadius: BorderRadius.circular(HmpRadii.card),
          border: Border.all(color: const Color(0x0D2A2021)),
          boxShadow: HmpShadows.card,
        ),
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: HmpColors.plum800,
                borderRadius: BorderRadius.circular(HmpRadii.card),
              ),
              child: const Icon(Icons.place, size: 36, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.appTitle,
              style: const TextStyle(
                fontFamily: HmpFonts.ui,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: HmpColors.plum900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.versionLine(AppInfo.version),
              style: const TextStyle(
                fontFamily: HmpFonts.ui,
                fontSize: 12,
                color: HmpColors.mauve600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.appMission,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: HmpFonts.ui,
                fontSize: 13.5,
                height: 1.45,
                color: HmpColors.plum700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
