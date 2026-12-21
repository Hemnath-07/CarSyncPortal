import 'package:flutter/material.dart';

import 'theme_controller.dart';

class AppTheme {
  AppTheme._();

  static const Color criticalColor = Color(0xFFEF4444);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color infoColor = Color(0xFF38BDF8);
  static const Color successColor = Color(0xFF10B981);

  static ThemeData buildTheme({
    required AppAccentPalette accent,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: accent.seedColor,
      brightness: brightness,
    );

    final colorScheme = isDark
        ? baseScheme.copyWith(
            surface: const Color(0xFF0B1120),
            surfaceContainerLowest: const Color(0xFF070C18),
            surfaceContainerLow: const Color(0xFF11192C),
            surfaceContainer: const Color(0xFF162036),
            surfaceContainerHigh: const Color(0xFF1C2942),
            surfaceContainerHighest: const Color(0xFF243452),
            outlineVariant: const Color(0xFF283854),
          )
        : baseScheme.copyWith(
            surface: const Color(0xFFF4F7FB),
            surfaceContainerLowest: const Color(0xFFFFFFFF),
            surfaceContainerLow: const Color(0xFFFFFFFF),
            surfaceContainer: const Color(0xFFEEF2F8),
            surfaceContainerHigh: const Color(0xFFE5ECF5),
            surfaceContainerHighest: const Color(0xFFD9E2EE),
            outlineVariant: const Color(0xFFD4DDE9),
          );

    final textTheme = _buildTextTheme(
      isDark ? Typography.material2021().white : Typography.material2021().black,
      colorScheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surfaceContainerLow,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withAlpha(isDark ? 180 : 210),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainer.withAlpha(isDark ? 190 : 140),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant.withAlpha(180),
        thickness: 1,
      ),
    );
  }

  static TextTheme _buildTextTheme(TextTheme base, Color onSurface) {
    return base.apply(
      bodyColor: onSurface,
      displayColor: onSurface,
    );
  }
}
