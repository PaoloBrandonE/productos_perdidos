import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// Prevents literal Google API key values from re-entering versioned sources.
void main() {
  test(
    'Versioned configuration templates contain no literal Google API keys',
    () {
      final pattern = RegExp(r'AIza[0-9A-Za-z_-]{35}');
      for (final path in [
        'lib/config/firebase_config.dart',
        'config/dev.example.json',
        'android/app/google-services.example.json',
      ]) {
        expect(
          pattern.hasMatch(File(path).readAsStringSync()),
          isFalse,
          reason: path,
        );
      }
    },
  );
}
