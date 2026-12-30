import 'package:flutter/material.dart';

/// Taken from the owner's design: deep green, gold and ink on a pale page.
abstract final class AppColors {
  static const green = Color(0xFF024F45);
  static const ink = Color(0xFF0E2A3D);
  static const tint = Color(0xFFD5ECE6);
  static const pale = Color(0xFFEAF3F7);
  static const page = Color(0xFFF5F9FC);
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
    seedColor: AppColors.green,
    primary: AppColors.green,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.ink,
    error: AppColors.error,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  const label = TextStyle(fontSize: 17, fontWeight: FontWeight.w700);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.page,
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
        side: const BorderSide(color: AppColors.green, width: 1.5),
        textStyle: label,
      ),
    ),
  );
}
