import 'package:flutter/material.dart';

/// Bảng màu cho lớp vỏ "CleanBoost".
/// Cố tình chọn tông xanh lá "tối ưu/sạch" trông đáng tin, kiểu app dọn rác thật.
class AppColors {
  static const brand = Color(0xFF16A34A); // xanh lá "boost"
  static const brandDark = Color(0xFF065F46);
  static const danger = Color(0xFFDC2626); // dùng cho màn lật tẩy
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const surface = Color(0xFFF1F5F9);
}

ThemeData buildTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      primary: AppColors.brand,
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.white,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}
