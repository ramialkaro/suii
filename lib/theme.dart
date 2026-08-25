import 'package:flutter/material.dart';

/// Stadium at night: a near-black ground, gold as the only loud colour,
/// and a pitch green that only ever shows up as turf.
abstract final class SuiiColors {
  static const night = Color(0xFF07090D);
  static const panel = Color(0xFF0D1017);
  static const panelHigh = Color(0xFF12161F);
  static const gold = Color(0xFFF5C518);
  static const goldHot = Color(0xFFFFDD55);
  static const pitch = Color(0xFF1FD67A);
  static const ink = Color(0xFFF4F6FA);
  static const muted = Color(0xFF8B93A4);
  static const dim = Color(0xFF5D6577);
  static const line = Color(0x17FFFFFF);
}

ThemeData buildSuiiTheme() {
  const scheme = ColorScheme.dark(
    primary: SuiiColors.gold,
    onPrimary: Color(0xFF0A0A0A),
    secondary: SuiiColors.pitch,
    surface: SuiiColors.panel,
    onSurface: SuiiColors.ink,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: SuiiColors.night,
    fontFamily: 'Anton',
    navigationBarTheme: const NavigationBarThemeData(
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontFamily: '', fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .2),
      ),
    ),
    textTheme: const TextTheme(
      // Anton is the shouting voice; everything readable uses the
      // platform face so long copy stays comfortable.
      displayLarge: TextStyle(fontFamily: 'Anton', fontSize: 64, height: 1, color: SuiiColors.ink),
      displayMedium: TextStyle(fontFamily: 'Anton', fontSize: 44, height: 1, color: SuiiColors.ink),
      titleLarge: TextStyle(fontFamily: '', fontSize: 20, fontWeight: FontWeight.w700, color: SuiiColors.ink),
      titleMedium: TextStyle(fontFamily: '', fontSize: 16, fontWeight: FontWeight.w600, color: SuiiColors.ink),
      bodyMedium: TextStyle(fontFamily: '', fontSize: 15, height: 1.55, color: SuiiColors.muted),
      bodySmall: TextStyle(fontFamily: '', fontSize: 13, height: 1.5, color: SuiiColors.muted),
      labelSmall: TextStyle(
        fontFamily: '',
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.6,
        color: SuiiColors.dim,
      ),
    ),
  );
}
