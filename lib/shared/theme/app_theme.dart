import 'package:flutter/material.dart';

/// Shared visual defaults; feature modules do not own the application theme.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
  );
}
