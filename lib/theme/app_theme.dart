import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  // Modern flat color palette
  static const Color darkPurple = Color(0xFF1A1A2E);
  static const Color lightPurple = Color(0xFF16213E);
  static const Color yellow = Color(0xFFFFC107);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFF9E9E9E);
  static const Color darkGray = Color(0xFF424242);
  static const Color surface = Color(0xFF263238);
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF4CAF50);

  static const SystemUiOverlayStyle systemOverlayStyle = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: yellow,
      scaffoldBackgroundColor: darkPurple,
      colorScheme: const ColorScheme.dark(
        primary: yellow,
        secondary: lightPurple,
        surface: surface,
        error: error,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: yellow,
          foregroundColor: darkPurple,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: yellow,
          fontSize: 48,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
          height: 1.2,
        ),
        displayMedium: TextStyle(
          color: white,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          height: 1.3,
        ),
        headlineMedium: TextStyle(
          color: white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
        bodyLarge: TextStyle(
          color: white,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          color: lightGray,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        labelLarge: TextStyle(
          color: white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}

