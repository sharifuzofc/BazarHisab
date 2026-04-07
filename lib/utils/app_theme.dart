import 'package:flutter/material.dart';

/// Premium color palette and theme for Bazar Hisab
class AppTheme {
  // Light theme - Rich emerald & amber palette
  static const Color _primaryLight = Color(0xFF0D9488);      // Teal 600
  static const Color _primaryVariantLight = Color(0xFF0F766E); // Teal 700
  static const Color _secondaryLight = Color(0xFFD97706);    // Amber 600
  // ignore: unused_field
  static const Color _accentLight = Color(0xFFF59E0B);       // Amber 500
  static const Color _surfaceLight = Color(0xFFF8FAFC);      // Slate 50
  static const Color _cardLight = Color(0xFFFFFFFF);
  static const Color _errorLight = Color(0xFFDC2626);

  // Dark theme - Deep teal & warm accents
  static const Color _primaryDark = Color(0xFF2DD4BF);      // Teal 400
  // ignore: unused_field
  static const Color _primaryVariantDark = Color(0xFF14B8A6); // Teal 500
  static const Color _secondaryDark = Color(0xFFFBBF24);    // Amber 400
  static const Color _surfaceDark = Color(0xFF0F172A);      // Slate 900
  static const Color _cardDark = Color(0xFF1E293B);          // Slate 800
  static const Color _errorDark = Color(0xFFF87171);

  // Chart colors - vibrant, distinct palette
  static const List<Color> chartColors = [
    Color(0xFF0D9488),  // Teal
    Color(0xFFD97706),  // Amber
    Color(0xFF7C3AED),  // Violet
    Color(0xFFEC4899),  // Pink
    Color(0xFF06B6D4),  // Cyan
  ];

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: _primaryLight,
        onPrimary: Colors.white,
        primaryContainer: Color(0xFFCCFBF1),  // Teal 100
        onPrimaryContainer: _primaryVariantLight,
        secondary: _secondaryLight,
        onSecondary: Colors.white,
        secondaryContainer: Color(0xFFFEF3C7),  // Amber 100
        onSecondaryContainer: Color(0xFF92400E),
        surface: _surfaceLight,
        onSurface: Color(0xFF0F172A),
        surfaceContainerHighest: _cardLight,
        error: _errorLight,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: _surfaceLight,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: _primaryLight,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: _cardLight,
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryLight,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _primaryLight,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _cardLight,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primaryLight, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _primaryLight,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFE2E8F0),
        selectedColor: _primaryLight,
        labelStyle: const TextStyle(fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: _primaryDark,
        onPrimary: Color(0xFF0F172A),
        primaryContainer: Color(0xFF134E4A),
        onPrimaryContainer: _primaryDark,
        secondary: _secondaryDark,
        onSecondary: Color(0xFF0F172A),
        secondaryContainer: Color(0xFF422006),
        onSecondaryContainer: _secondaryDark,
        surface: _surfaceDark,
        onSurface: Color(0xFFF1F5F9),
        surfaceContainerHighest: _cardDark,
        error: _errorDark,
        onError: Color(0xFF0F172A),
      ),
      scaffoldBackgroundColor: _surfaceDark,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: _surfaceDark,
        foregroundColor: Color(0xFFF1F5F9),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Color(0xFFF1F5F9),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: _cardDark,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _primaryDark,
          foregroundColor: const Color(0xFF0F172A),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _cardDark,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primaryDark, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _primaryDark,
        foregroundColor: Color(0xFF0F172A),
        elevation: 4,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF334155),
        selectedColor: _primaryDark,
        labelStyle: const TextStyle(fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
