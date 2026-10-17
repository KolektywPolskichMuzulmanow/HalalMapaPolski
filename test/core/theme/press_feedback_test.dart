import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/core/theme/theme.dart';
import 'package:halal_map_polskie/shared/widgets/tappable.dart';

/// Pressed items use the platform's own feedback and never shrink
/// (006 FR-018, TC-7b).
void main() {
  void expectNoShrink() {
    final inTappable = find.descendant(
      of: find.byType(Tappable),
      matching: find.byWidgetPredicate(
        (w) => w is AnimatedScale || w is ScaleTransition || w is Transform,
      ),
    );
    expect(inTappable, findsNothing);
  }

  Widget host() => MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: Tappable(
              onTap: () {},
              semanticLabel: 'Chip',
              borderRadius: BorderRadius.circular(999),
              child: Ink(
                width: 120,
                height: 44,
                color: const Color(0xFFF4DCBC),
              ),
            ),
          ),
        ),
      );

  testWidgets('Android: ripple ink, no scale', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(host());

    expect(
      Theme.of(tester.element(find.byType(Tappable))).splashFactory,
      InkRipple.splashFactory,
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Tappable)),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final ink = Material.of(tester.element(find.byType(InkWell)));
    expect(ink, paints..circle()); // the ripple
    expectNoShrink();

    await gesture.up();
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('iOS: highlight only, no splash, no scale', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(host());

    final theme = Theme.of(tester.element(find.byType(Tappable)));
    expect(theme.splashFactory, NoSplash.splashFactory);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Tappable)),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final ink = Material.of(tester.element(find.byType(InkWell)));
    expect(ink, paints..rrect()); // the highlight
    expect(ink, isNot(paints..circle())); // no ripple on iOS
    expectNoShrink();

    await gesture.up();
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });
}
