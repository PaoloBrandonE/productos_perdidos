import 'package:flutter/material.dart';
import 'app/app.dart';
import 'data/services/app_services.dart';

/// Initialize infrastructure and run the app. No feature logic in this file.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AppServices.initialize();
    runApp(const CampusApp());
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'No pudimos conectar con Firebase. Revisa tu conexión y vuelve a cargar la página.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
