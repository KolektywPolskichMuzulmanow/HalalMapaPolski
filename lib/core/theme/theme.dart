import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(brightness: Brightness.light);
  static ThemeData get dark => _build(brightness: Brightness.dark);

  static ThemeData _build({required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: isDark ? HmpColors.sand400 : HmpColors.plum800,
      onPrimary: isDark ? HmpColors.plum900 : HmpColors.cream50,
      secondary: HmpColors.mauve600,
      onSecondary: HmpColors.cream50,
      surface: isDark ? HmpColors.plum950 : HmpColors.cream50,
      onSurface: isDark ? HmpColors.cream50 : HmpColors.plum900,
      error: HmpColors.closed,
      onError: HmpColors.cream50,
    );

    final ink = isDark ? HmpColors.cream50 : HmpColors.plum900;
    final body = isDark ? HmpColors.sand300 : HmpColors.plum700;
    final meta = isDark ? HmpColors.sand400 : HmpColors.muted;

    // TeX Gyre Heros has no Arabic glyphs, so Noto Sans Arabic is the fallback
    // for every style (006 research R6).
    const arabicFallback = <String>[HmpFonts.arabic];

    // Platform-native press feedback instead of the old shrink-on-press
    // animation (006 FR-018): ripple on Android, a plain highlight on iOS.
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: HmpFonts.ui,
      fontFamilyFallback: arabicFallback,
      shadowColor: HmpColors.plum950,
      splashFactory: isIOS ? NoSplash.splashFactory : InkRipple.splashFactory,
      highlightColor: HmpColors.plum800.withValues(alpha: 0.08),
      splashColor: HmpColors.plum800.withValues(alpha: 0.12),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: HmpColors.cream100,
        surfaceTintColor: Colors.transparent,
        indicatorColor: HmpColors.sand300,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? HmpColors.plum900
                : HmpColors.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          // 11 sp so every label fits one line in a 72 dp column on a
          // 360 dp phone in pl/en/ar (006 NFR-004; Arabic "الملف الشخصي"
          // needs 77 dp at 12 sp).
          (states) => TextStyle(
            fontFamily: HmpFonts.ui,
            fontFamilyFallback: arabicFallback,
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? HmpColors.plum900
                : HmpColors.muted,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? HmpColors.plum800
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? HmpColors.cream50
                : HmpColors.plum800,
          ),
          side: const WidgetStatePropertyAll(
            BorderSide(color: HmpColors.sand400),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: HmpFonts.ui,
              fontFamilyFallback: arabicFallback,
              fontSize: HmpType.meta,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      textTheme: TextTheme(
        displayMedium: TextStyle(
          fontFamily: HmpFonts.ui,
          fontFamilyFallback: arabicFallback,
          fontSize: HmpType.h1,
          fontWeight: FontWeight.w700,
          letterSpacing: HmpType.h1Tightest,
          color: ink,
          height: 1.15,
        ),
        headlineSmall: TextStyle(
          fontFamily: HmpFonts.ui,
          fontFamilyFallback: arabicFallback,
          fontSize: HmpType.h2,
          fontWeight: FontWeight.w700,
          height: 1.2,
          color: ink,
        ),
        bodyLarge: TextStyle(
          fontFamily: HmpFonts.ui,
          fontFamilyFallback: arabicFallback,
          fontSize: HmpType.body,
          height: 1.4,
          color: body,
        ),
        bodyMedium: TextStyle(
          fontFamily: HmpFonts.ui,
          fontFamilyFallback: arabicFallback,
          fontSize: HmpType.meta,
          color: meta,
        ),
        labelSmall: TextStyle(
          fontFamily: HmpFonts.ui,
          fontFamilyFallback: arabicFallback,
          fontSize: HmpType.tiny,
          fontWeight: FontWeight.w700,
          color: meta,
        ),
      ),
    );
  }

  const AppTheme._();
}
