/// How long the client's splash artwork stays up (006 FR-009): long enough to
/// register on fast phones, never longer than startup itself needs.
abstract final class SplashTiming {
  static const firstLaunchMin = Duration(milliseconds: 1500);
  static const returningMin = Duration(milliseconds: 800);

  /// Time still to wait, given how long ago the artwork first appeared
  /// ([elapsed], measured from app start). Zero once the minimum has passed.
  static Duration remaining({
    required Duration elapsed,
    required bool firstLaunch,
  }) {
    final left = (firstLaunch ? firstLaunchMin : returningMin) - elapsed;
    return left.isNegative ? Duration.zero : left;
  }
}
