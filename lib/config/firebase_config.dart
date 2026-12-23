import 'package:firebase_core/firebase_core.dart';

/// Public web identifiers, not administrator credentials.
/// Override with --dart-define-from-file for another environment.
abstract final class FirebaseConfig {
  static const options = FirebaseOptions(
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
  static const emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
}
