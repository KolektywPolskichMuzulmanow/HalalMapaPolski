import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/links/external_link_launcher.dart';
import 'package:halal_map_polskie/features/map/presentation/widgets/map_attribution.dart';
import 'package:halal_map_polskie/l10n/generated/app_localizations.dart';

class _Launcher implements ExternalLinkLauncher {
  final urls = <String>[];

  @override
  Future<bool> open(Uri uri) async {
    urls.add(uri.toString());
    return true;
  }
}

void main() {
  testWidgets('Map credits wrap and open the correct pages', (tester) async {
    final launcher = _Launcher();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [externalLinkLauncherProvider.overrideWithValue(launcher)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(width: 280, child: MapAttribution()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(Image));
    await tester.tap(find.text('© MapTiler'));
    await tester.tap(find.text('© OpenStreetMap contributors'));
    await tester.pumpAndSettle();
    expect(launcher.urls, [
      'https://www.maptiler.com/',
      'https://www.maptiler.com/copyright/',
      'https://www.openstreetmap.org/copyright',
    ]);
  });
}
