import 'package:flutter/material.dart';

/// Taken from the sky-blue shirt and navy of the Nepali school uniform.
abstract final class AppColors {
  static const navy = Color(0xFF12284C);
  static const sky = Color(0xFFBFE0F5);
  static const paleSky = Color(0xFFEEF6FC);
  static const marigold = Color(0xFFF2A31B);
  static const muted = Color(0xFF475A7A);
  static const line = Color(0xFFD5DEEA);
  static const outline = Color(0xFF6B7F9E);
  static const forest = Color(0xFF2E6B4F);
  static const mint = Color(0xFFD3EBDD);
  static const error = Color(0xFFB3261E);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.navy,
    primary: AppColors.navy,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.navy,
    error: AppColors.error,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  const label = TextStyle(fontSize: 17, fontWeight: FontWeight.w700);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.white,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 50),
        shape: shape,
        textStyle: label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 50),
        shape: shape,
        side: const BorderSide(color: AppColors.navy, width: 1.5),
        textStyle: label,
      ),
    ),
  );
}
