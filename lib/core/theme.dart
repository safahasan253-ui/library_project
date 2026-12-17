import 'package:flutter/material.dart';

class AppColors {
  static const darkGreen = Color(0xFF1E4D3F);
  static const deepGreen = Color(0xFF244E42);
  static const cream = Color(0xFFFBF7E8);
  static const navIdle = Color(0xFF4F7A6C);
  static const error = Color(0xFFFFC9C0);
  static const shadow = Color(0x66000000);
}

const _coverPalette = <Color>[
  Color(0xFF8E5B6B),
  Color(0xFF6B5B3E),
  Color(0xFF3F6D8E),
  Color(0xFF8E3F3F),
  Color(0xFF4F4F7A),
  Color(0xFF4A7A5A),
  Color(0xFF7A6A3A),
  Color(0xFF3D3D3D),
];

Color coverColor(int id) => _coverPalette[id.abs() % _coverPalette.length];

/// The sage -> deep green background used on every screen.
/// [compact] darkens sooner, for list screens that start near the top.
BoxDecoration screenGradient({bool compact = false}) {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: compact
          ? const [Color(0xFFB5CCBD), Color(0xFF5E8C7B), Color(0xFF2F6657), Color(0xFF244E42)]
          : const [
              Color(0xFFB5CCBD),
              Color(0xFF86AA98),
              Color(0xFF3C6F5F),
              Color(0xFF27564A),
              Color(0xFF244E42),
            ],
      stops: compact ? const [0.0, 0.12, 0.3, 1.0] : const [0.0, 0.3, 0.62, 0.85, 1.0],
    ),
  );
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.darkGreen),
    scaffoldBackgroundColor: AppColors.deepGreen,
  );
}

/// Outlined, transparent field like the ones on the design's login screens.
InputDecoration lightField(String label, {IconData? icon}) {
  OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c, width: 1.2),
      );
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.white70),
    floatingLabelStyle: const TextStyle(color: Colors.white),
    prefixIcon: icon == null ? null : Icon(icon, color: Colors.white70),
    border: border(Colors.white70),
    enabledBorder: border(Colors.white70),
    focusedBorder: border(Colors.white),
    errorBorder: border(AppColors.error),
    focusedErrorBorder: border(AppColors.error),
    errorStyle: const TextStyle(color: AppColors.error),
  );
}
