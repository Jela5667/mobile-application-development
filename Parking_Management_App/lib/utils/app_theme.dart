import 'package:flutter/material.dart';

class AppTheme {
  // Primary Palette (Google Stitch Dark Navy & Modern Accents)
  static const Color primaryDarkNavy = Color(0xFF17365D);
  static const Color primaryNavyLight = Color(0xFF234B80);
  static const Color backgroundLightBlue = Color(0xFFF4F7FC);
  static const Color cardWhite = Colors.white;

  // Status & Indication Colors
  static const Color availableGreen = Color(0xFF10B981);
  static const Color availableGreenBg = Color(0xFFECFDF5);
  static const Color occupiedRed = Color(0xFFEF4444);
  static const Color occupiedRedBg = Color(0xFFFEF2F2);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color warningOrangeBg = Color(0xFFFFFBEB);

  // Gradient definitions
  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF0F2027), Color(0xFF17365D), Color(0xFF234B80)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentCardGradient = LinearGradient(
    colors: [Color(0xFF17365D), Color(0xFF2A5298)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryDarkNavy,
      scaffoldBackgroundColor: backgroundLightBlue,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryDarkNavy,
        primary: primaryDarkNavy,
        secondary: primaryNavyLight,
        surface: cardWhite,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDarkNavy,
        foregroundColor: Colors.white,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 2,
        shadowColor: Colors.black26,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryDarkNavy,
        unselectedItemColor: Color(0xFF64748B),
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontSize: 11),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      cardTheme: CardThemeData(
        color: cardWhite,
        elevation: 2.5,
        shadowColor: const Color(0x1A000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryDarkNavy, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: occupiedRed, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDarkNavy,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: primaryDarkNavy.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
