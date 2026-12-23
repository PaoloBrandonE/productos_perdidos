import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Public platform identifiers; authentication and rules protect the data.
abstract final class FirebaseConfig {
  static FirebaseOptions get options =>
      optionsFor(isWeb: kIsWeb, platform: defaultTargetPlatform);

  static FirebaseOptions optionsFor({
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    if (isWeb) return web;
    if (platform == TargetPlatform.android) return android;
    throw UnsupportedError('Esta aplicación admite Android y Web.');
  }

  static const web = FirebaseOptions(
    apiKey: String.fromEnvironment(
      'FIREBASE_API_KEY',
      defaultValue: 'AIzaSyDcGx3FrP7ipzzhVHWUGcvoNBAtPCdNhLI',
    ),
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
    apiKey: String.fromEnvironment(
      'FIREBASE_ANDROID_API_KEY',
      defaultValue: 'AIzaSyBmXOdRUPI2rtRgslxdvsL5TUyNvETl8Os',
    ),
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
