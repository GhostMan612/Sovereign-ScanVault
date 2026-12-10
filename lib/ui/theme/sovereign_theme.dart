// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

import 'package:flutter/material.dart';

class SovereignTheme {
  static const Color background = Color(0xFF0A0E0C);
  static const Color surface = Color(0xFF121A16);
  static const Color primaryGreen = Color(0xFF39FF88);
  static const Color accentAmber = Color(0xFFFFB000);
  static const Color textPrimary = Color(0xFFE6F4EA);
  static const Color textMuted = Color(0xFF8AA896);
  static const Color borderSubtle = Color(0xFF24352C);

  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primaryGreen,
        secondary: accentAmber,
        surface: surface,
        onPrimary: background,
        onSecondary: background,
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: borderSubtle),
        ),
      ),
      useMaterial3: true,
    );
  }
}
