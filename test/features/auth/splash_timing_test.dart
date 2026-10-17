import 'package:flutter_test/flutter_test.dart';
import 'package:halal_map_polskie/features/auth/domain/splash_timing.dart';

void main() {
  Duration ms(int v) => Duration(milliseconds: v);

  test('first launch holds 1.5 s from app start (FR-009)', () {
    expect(
      SplashTiming.remaining(elapsed: ms(200), firstLaunch: true),
      ms(1300),
    );
  });

  test('later launches hold 0.8 s', () {
    expect(
      SplashTiming.remaining(elapsed: ms(200), firstLaunch: false),
      ms(600),
    );
  });

  test('a slow startup is never held longer', () {
    expect(
      SplashTiming.remaining(elapsed: ms(2000), firstLaunch: true),
      Duration.zero,
    );
    expect(
      SplashTiming.remaining(elapsed: ms(900), firstLaunch: false),
      Duration.zero,
    );
  });
}
