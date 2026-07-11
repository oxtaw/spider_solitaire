import 'package:flutter/material.dart';

class AppTheme {
  static const Color tableGreen = Color(0xFF1B5E20);
  static const Color darkGreen = Color(0xFF0D3311);
  static const Color cardWhite = Color(0xFFF5F5F5);
  static const Color cardBlack = Color(0xFF212121);
  static const Color gold = Color(0xFFFFD700);
  static const Color redSuit = Color(0xFFD32F2F);
  static const Color blackSuit = Color(0xFF212121);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: tableGreen,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: Colors.white70,
        surface: darkGreen,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: Colors.white, fontSize: 18),
        bodyMedium: TextStyle(color: Colors.white70, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Colors.white24),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
