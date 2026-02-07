// utils/app_theme.dart
import 'package:flutter/material.dart';
class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primarySwatch: Colors.green,
    scaffoldBackgroundColor: Colors.grey[100],
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );

  static const Color activeGreen = Color(0xFF4CAF50);
  static const Color inactiveRed = Color(0xFFF44336);
  static const Color cardGreen = Color(0xFF66BB6A);
  static const Color cardRed = Color(0xFFE57373);
  static const Color primaryRed = Color(0xFFE53935);
  static const Color accentGold = Color(0xFFFFB300);
}
