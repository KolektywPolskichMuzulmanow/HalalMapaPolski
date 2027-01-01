import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Time since the app process started showing the splash artwork. `main()`
/// overrides it with a stopwatch started on its very first line — the closest
/// Dart-side proxy for when the native launch screen appeared (006 FR-009).
/// Tests override it with a fixed duration.
final launchElapsedProvider = Provider<Duration Function()>((ref) {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsed;
});
