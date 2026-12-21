import 'package:flutter/material.dart';

/// The one palette used by every screen (auth + catalog).
class AppColors {
  // Greens, dark -> light.
  static const darkGreen = Color(0xFF1E4D3F); // text / icons on the light sage area
  static const deepGreen = Color(0xFF244E42); // scaffold + dark end of gradients
  static const mainGreen = Color(0xFF2F6657);
  static const mediumGreen = Color(0xFF4F7A6C);
  static const sage = Color(0xFFB5CCBD);
  static const paleGreen = Color(0xFFE3EBE5);

  static const cream = Color(0xFFFBF7E8); // bottom navigation bar
  static const navIdle = mediumGreen;
  static const error = Color(0xFFFFC9C0);
  static const shadow = Color(0x66000000);

  // Form fields.
  static const fieldFill = Color(0x22FFFFFF);
  static const fieldBorder = Color(0xFFDCE8E0);
  static const hint = Color(0xFFCFDDD4);

  /// Darker gradient for the auth screens (login / register / verify),
  /// built from the same greens as [screenGradient].
  static const authGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [mediumGreen, mainGreen, deepGreen],
  );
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

/// The sage -> deep green background used on the app screens.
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
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.mainGreen,
    brightness: Brightness.dark,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.deepGreen,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.darkGreen,
        disabledBackgroundColor: const Color(0x66FFFFFF),
        disabledForegroundColor: const Color(0xAAFFFFFF),
        minimumSize: const Size(double.infinity, 48),
        elevation: 0,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white, width: 1.2),
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Colors.white),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.cream,
      contentTextStyle: TextStyle(color: AppColors.darkGreen, fontWeight: FontWeight.w600),
    ),
  );
}

/// Outlined, softly filled field used for EVERY text input in the app
/// (login, register, edit profile, add/edit book).
InputDecoration lightField(String label, {IconData? icon, String? hint, Widget? suffixIcon}) {
  OutlineInputBorder border(Color c, [double w = 1.2]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
    labelStyle: const TextStyle(color: Colors.white70),
    floatingLabelStyle: const TextStyle(color: Colors.white),
    filled: true,
    fillColor: AppColors.fieldFill,
    prefixIcon: icon == null ? null : Icon(icon, color: Colors.white70),
    suffixIcon: suffixIcon,
    border: border(AppColors.fieldBorder),
    enabledBorder: border(AppColors.fieldBorder),
    focusedBorder: border(Colors.white, 1.6),
    errorBorder: border(AppColors.error),
    focusedErrorBorder: border(AppColors.error, 1.6),
    errorStyle: const TextStyle(color: AppColors.error),
  );
}
