import 'package:flutter/material.dart';

/// Material 3 themes built from a single seed color.
///
/// The seed is the only color literal in the app. Everything else reads
/// `Theme.of(context).colorScheme`.
class AppTheme {
  const AppTheme._();

  static const Color _seed = Color(0xFF5B5BD6);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
    );
  }
}
