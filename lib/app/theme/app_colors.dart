import 'package:flutter/material.dart';

/// Design tokens (spec 5.1).
class AppColors {
  const AppColors({
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.success,
    required this.error,
    required this.border,
  });

  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color success;
  final Color error;
  final Color border;

  static const light = AppColors(
    background: Color(0xFFF7F6F2),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF252525),
    textSecondary: Color(0xFF5F5B54),
    accent: Color(0xFFA89983),
    success: Color(0xFF70856D),
    error: Color(0xFFA94242),
    border: Color(0xFFDDD9D0),
  );

  static const dark = AppColors(
    background: Color(0xFF121212),
    surface: Color(0xFF1C1C1E),
    textPrimary: Color(0xFFF2F0EB),
    textSecondary: Color(0xFFB8B5AF),
    accent: Color(0xFFB9A78C),
    success: Color(0xFF819B7D),
    error: Color(0xFFF08E8E),
    border: Color(0xFF383838),
  );
}

/// Spacing scale in dp.
class Space {
  static const double xs = 4, s = 8, m = 12, l = 16, xl = 24, xxl = 32;
}
