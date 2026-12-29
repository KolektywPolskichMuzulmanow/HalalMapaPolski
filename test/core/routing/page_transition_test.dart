import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  // go_router picks the page type from the MaterialApp it finds above it. When
  // it finds none (go_router 18 looks for material_ui's), routes silently
  // become pages without a transition or the iPhone swipe-back gesture.
  testWidgets('routes are Material pages with a transition', (tester) async {
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, __) => const Text('home'))],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    final route = ModalRoute.of(tester.element(find.text('home')))!;
    expect(route.settings, isA<MaterialPage<void>>());
    expect(route.transitionDuration, greaterThan(Duration.zero));
  });
}
