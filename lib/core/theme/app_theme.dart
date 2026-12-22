import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colores principales
  static const Color feltGreen = Color(0xFF1A4D2E);
  static const Color boneWhite = Color(0xFFF5F0E8);
  static const Color gold = Color(0xFFFFD700);
  static const Color crimsonRed = Color(0xFFDC143C);
  static const Color darkGreen = Color(0xFF0F2D1A);
  static const Color lightGreen = Color(0xFF2E7D52);
  static const Color royalBlue = Color(0xFF1976D2);

  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: feltGreen,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: crimsonRed,
        surface: darkGreen,
      ),
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: boneWhite,
        displayColor: boneWhite,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: darkGreen,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}