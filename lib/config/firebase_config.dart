import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Platform identifiers; API key values are injected from ignored local config.
abstract final class FirebaseConfig {
  static FirebaseOptions get options =>
      optionsFor(isWeb: kIsWeb, platform: defaultTargetPlatform);

  static bool configuredFor({
    required bool isWeb,
    required TargetPlatform platform,
  }) => optionsFor(isWeb: isWeb, platform: platform).apiKey.trim().isNotEmpty;

  static void requireConfiguration() {
    if (!configuredFor(isWeb: kIsWeb, platform: defaultTargetPlatform)) {
      throw StateError(
        'Falta la configuración local de Firebase. Ejecuta con '
        '--dart-define-from-file=config/dev.local.json.',
      );
    }
  }

  static FirebaseOptions optionsFor({
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    if (isWeb) return web;
    if (platform == TargetPlatform.android) return android;
    throw UnsupportedError('Esta aplicación admite Android y Web.');
  }

  static const web = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    appId: String.fromEnvironment(
      'FIREBASE_APP_ID',
      defaultValue: '1:423841914292:web:bb55a08852a52d8483a6e1',
    ),
    messagingSenderId: '423841914292',
    projectId: String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
      defaultValue: 'objetos-perdidos-a8668',
    ),
    authDomain: 'objetos-perdidos-a8668.firebaseapp.com',
  );
  static const android = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
    appId: String.fromEnvironment(
      'FIREBASE_ANDROID_APP_ID',
      defaultValue: '1:423841914292:android:4c82dbcc2151d33a83a6e1',
    ),
    messagingSenderId: '423841914292',
    projectId: String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
      defaultValue: 'objetos-perdidos-a8668',
    ),
  );

  /// For Android emulators use 10.0.2.2 to reach Firebase emulators on the PC.
  static const emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
}
