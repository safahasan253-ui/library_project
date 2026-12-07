


import 'package:flutter/material.dart';

class AppTheme {
  // Main colors
  static const Color deepGreen = Color(0xFF153F3B);
  static const Color mainGreen = Color(0xFF315F59);
  static const Color mediumGreen = Color(0xFF54796F);
  static const Color lightGreen = Color(0xFFA9BDB1);

  static const Color paleGreen = Color(0xFFE3EBE5);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGrey = Color(0xFFF2F4F1);
  static const Color textGrey = Color(0xFFBFCFC7);

  static const Color fieldBackground = Color(0x22FFFFFF);
  static const Color fieldBorder = Color(0xFFDCE8E0);

  // Background gradient
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      mediumGreen,
      mainGreen,
      deepGreen,
    ],
  );

  // Application theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      colorScheme: ColorScheme.fromSeed(
        seedColor: mainGreen,
        brightness: Brightness.dark,
      ),

      scaffoldBackgroundColor: mainGreen,

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: fieldBackground,
        hintStyle: TextStyle(
          color: textGrey,
          fontSize: 14,
        ),
        labelStyle: TextStyle(color: white),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: fieldBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: white, width: 1.5),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: white,
          foregroundColor: deepGreen,
          minimumSize: const Size(double.infinity, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
