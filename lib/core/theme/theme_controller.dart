import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppAccentPalette {
  cobalt('Electric Cobalt', Color(0xFF2563EB)),
  emerald('Emerald Pulse', Color(0xFF059669)),
  amber('Amber Ignite', Color(0xFFD97706)),
  crimson('Crimson Torque', Color(0xFFDC2626)),
  indigo('Royal Indigo', Color(0xFF4F46E5)),
  teal('Teal Horizon', Color(0xFF0D9488));

  const AppAccentPalette(this.label, this.seedColor);

  final String label;
  final Color seedColor;
}

class AppThemeState {
  const AppThemeState({
    this.themeMode = ThemeMode.dark,
    this.accent = AppAccentPalette.cobalt,
  });

  final ThemeMode themeMode;
  final AppAccentPalette accent;

  bool get isDark => themeMode == ThemeMode.dark;

  AppThemeState copyWith({
    ThemeMode? themeMode,
    AppAccentPalette? accent,
  }) {
    return AppThemeState(
      themeMode: themeMode ?? this.themeMode,
      accent: accent ?? this.accent,
    );
  }
}

class ThemeController extends Notifier<AppThemeState> {
  @override
  AppThemeState build() => const AppThemeState();

  void toggleBrightness() {
    state = state.copyWith(
      themeMode: state.isDark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }

  void setAccent(AppAccentPalette accent) {
    state = state.copyWith(accent: accent);
  }
}

final themeControllerProvider =
    NotifierProvider<ThemeController, AppThemeState>(ThemeController.new);
