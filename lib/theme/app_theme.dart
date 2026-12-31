import 'package:flutter/material.dart';

class AppTheme {
  // Colorful casual palette
  static const Color primaryPurple = Color(0xFF6C3CE9);
  static const Color deepIndigo = Color(0xFF311B92);
  static const Color brightPink = Color(0xFFFF4D8D);
  static const Color sunnyYellow = Color(0xFFFFC93C);
  static const Color warmOrange = Color(0xFFFF8C42);
  static const Color skyBlue = Color(0xFF29B6F6);
  static const Color mintGreen = Color(0xFF22C55E);
  static const Color darkGreen = Color(0xFF15803D);
  static const Color coralRed = Color(0xFFEF4444);
  static const Color darkRed = Color(0xFFB91C1C);
  static const Color creamWhite = Color(0xFFFFFBF5);
  static const Color textDark = Color(0xFF1E1B4B);
  static const Color textMuted = Color(0xFF64748B);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6C3CE9),
      Color(0xFF8B5CF6),
      Color(0xFFEC4899),
    ],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFE066),
      Color(0xFFFFA928),
    ],
  );

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPurple,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: primaryPurple,
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          height: 1.3,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: textDark,
          height: 1.35,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textDark,
          height: 1.35,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: textDark,
          height: 1.35,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textDark,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textMuted,
          height: 1.4,
        ),
      ),
    );
  }
}
