import 'package:flutter/material.dart';

/// Bảng màu cho lớp vỏ "CleanBoost" và màn lật tẩy.
class AppColors {
  static const brand = Color(0xFF10B981); // xanh ngọc "boost" hiện đại
  static const brandDark = Color(0xFF065F46);
  static const brandSoft = Color(0xFFD1FAE5);
  static const accentBlue = Color(0xFF0EA5E9);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444); // dùng cho màn lật tẩy
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const surface = Color(0xFFF4F7FB);
  static const border = Color(0xFFE2E8F0);
}

ThemeData buildTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      primary: AppColors.brand,
      surface: AppColors.surface,
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.surface,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
