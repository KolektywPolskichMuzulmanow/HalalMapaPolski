import 'package:flutter/material.dart';

import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

/// Locate-me button: recenters the camera on the user dot. Rides just above
/// the sheet or card (007 FR-018).
class LocateMeFab extends StatelessWidget {
  const LocateMeFab({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.mapLocateMe,
      child: Material(
        color: HmpColors.cream50,
        borderRadius: BorderRadius.circular(14),
        elevation: 2,
        shadowColor: HmpColors.plum950,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.my_location, size: 22, color: HmpColors.plum800),
          ),
        ),
      ),
    );
  }
}
