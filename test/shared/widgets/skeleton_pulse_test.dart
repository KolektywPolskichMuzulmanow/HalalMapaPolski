import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/shared/widgets/skeleton_pulse.dart';

Widget _host({required bool disableAnimations}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: const SkeletonPulse(child: SizedBox(width: 40, height: 10)),
      ),
    );

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(SkeletonPulse),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  testWidgets('pulses its opacity while loading (FR-018, TC-7a)',
      (tester) async {
    await tester.pumpWidget(_host(disableAnimations: false));
    final start = _opacity(tester);
    await tester.pump(const Duration(milliseconds: 600));
    final mid = _opacity(tester);

    expect(start, 1.0);
    expect(mid, lessThan(start));
    expect(mid, greaterThanOrEqualTo(SkeletonPulse.minOpacity));
    expect(tester.hasRunningAnimations, isTrue);

    // Leave the tree so the repeating controller is disposed cleanly.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('is static at full opacity under reduced motion', (tester) async {
    await tester.pumpWidget(_host(disableAnimations: true));
    await tester.pump(const Duration(milliseconds: 600));

    expect(_opacity(tester), 1.0);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
