import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halal_map_polskie/core/links/external_link_launcher.dart';
import 'package:halal_map_polskie/core/theme/tokens.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

/// Opens [uri] via the shared [externalLinkLauncherProvider] and, on failure,
/// shows a brief localized SnackBar (004 FR-014 / 006 FR-025 / Constitution
/// §1.3). Never throws; used by Profile links and the E-sklepy shop links so
/// every external link behaves the same.
Future<void> openExternalUri(
  BuildContext context,
  WidgetRef ref,
  Uri uri,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final failedMessage = AppLocalizations.of(context).linkOpenFailed;
  final ok = await ref.read(externalLinkLauncherProvider).open(uri);
  // The messenger outlives the caller (e.g. a search overlay that closed).
  if (!ok && messenger.mounted) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(failedMessage),
        backgroundColor: HmpColors.plum800,
      ),
    );
  }
}

/// [openExternalUri] for a configured URL string (e.g. `Env.suggestFormUrl`).
Future<void> openExternalLink(
  BuildContext context,
  WidgetRef ref,
  String url,
) =>
    openExternalUri(context, ref, Uri.parse(url));
