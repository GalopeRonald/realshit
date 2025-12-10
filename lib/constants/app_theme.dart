import 'package:flutter/material.dart';

// --- APP THEME & CONSTANTS ---
class AppTheme {
  // LPU Colors (Mimicking your CSS variables)
  static const Color lpuRed = Color(0xFF800000);
  static const Color lpuDark = Color(0xFF600000);
  static const Color lpuGold = Color(0xFFF7C948);

  static const Color bgLight = Color(0xFFF4F6F9);
  static const Color textMain = Color(0xFF2D3748);
  static const Color textMuted = Color(0xFF718096);
  static const Color success = Color(0xFF48bb78); // Green
  static const Color danger = Color(0xFFf56565); // Red
  static const Color info = Color(0xFF3182ce); // Blue

  static ThemeData get theme => ThemeData(
    primaryColor: lpuRed,
    scaffoldBackgroundColor: bgLight,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(seedColor: lpuRed),
    useMaterial3: true,
  );
}