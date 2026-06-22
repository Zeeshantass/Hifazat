import 'package:flutter/material.dart';

class HifazatTheme {
  static const Color primary = Color(0xFF1565C0);
  static const Color onPrimary = Colors.white;
  static const Color background = Color(0xFFF4F6F9);
  static const Color surface = Colors.white;

  // US AQI / hazard status colours
  static const Color good = Color(0xFF4CAF50);
  static const Color moderate = Color(0xFFFFC107);
  static const Color sensitiveGroups = Color(0xFFFF9800);
  static const Color unhealthy = Color(0xFFE53935);
  static const Color veryUnhealthy = Color(0xFF8E24AA);
  static const Color hazardous = Color(0xFF6A0000);

  // Coming-soon stub cards
  static const Color stubBackground = Color(0xFFECEFF1);
  static const Color stubForeground = Color(0xFF90A4AE);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          color: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      );
}
