import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final seedColorProvider = StateProvider<Color?>((ref) => null);

class AppTheme {
  AppTheme._();

  static const _seedColor = Color(0xFF6750A4);

  static ColorScheme _buildScheme(Brightness brightness, {Color? seed}) {
    final color = seed ?? _seedColor;
    return ColorScheme.fromSeed(
      seedColor: color,
      brightness: brightness,
    );
  }

  static ThemeData light({Color? seed}) {
    final scheme = _buildScheme(Brightness.light, seed: seed);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: scheme.primaryContainer,
        elevation: 2,
      ),
    );
  }

  static ThemeData dark({Color? seed}) {
    final scheme = _buildScheme(Brightness.dark, seed: seed);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: scheme.primaryContainer,
        elevation: 2,
      ),
    );
  }
}
