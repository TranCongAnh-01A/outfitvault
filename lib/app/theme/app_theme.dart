import 'package:flutter/material.dart';

import 'app_colors.dart';

const _serif = 'serif';

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? AppColors.light : AppColors.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.textPrimary,
    onPrimary: c.background,
    secondary: c.accent,
    onSecondary: AppColors.light.textPrimary,
    error: c.error,
    onError: brightness == Brightness.light ? Colors.white : Colors.black,
    // Explicit containers: the defaults fall back to `error` itself, which put
    // dark text on dark red (UX-09).
    errorContainer: brightness == Brightness.light
        ? const Color(0xFFF6E1DE)
        : const Color(0xFF4A2626),
    onErrorContainer: brightness == Brightness.light
        ? const Color(0xFF5A1C1C)
        : const Color(0xFFFFDAD5),
    surface: c.surface,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    outline: c.border,
    outlineVariant: c.border,
    tertiary: c.success,
  );
  final base = ThemeData(brightness: brightness, useMaterial3: true);
  final text = base.textTheme
      .apply(bodyColor: c.textPrimary, displayColor: c.textPrimary)
      .copyWith(
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontFamily: _serif,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontFamily: _serif,
          color: c.textPrimary,
        ),
      );
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    textTheme: text,
    dividerColor: c.border,
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.border),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      indicatorColor: c.accent.withValues(alpha: 0.35),
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: c.textPrimary)),
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        side: BorderSide(color: c.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
