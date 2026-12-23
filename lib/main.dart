import 'package:flutter/material.dart';
import 'app/app.dart';
import 'config/firebase_config.dart';
import 'package:flutter/foundation.dart';
import 'data/services/app_services.dart';

/// Initialize infrastructure and run the app. No feature logic in this file.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AppServices.initialize();
    runApp(const CampusApp());
  } catch (_) {
    final configured = FirebaseConfig.configuredFor(
      isWeb: kIsWeb,
      platform: defaultTargetPlatform,
    );
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              configured
                  ? 'No pudimos conectar con Firebase. Revisa tu conexión y vuelve a cargar la página.'
                  : 'Falta la configuración local de Firebase. Consulta el README del proyecto.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
