import 'package:flutter/material.dart';
import '../shared/theme/app_theme.dart';
import 'app_router.dart';

/// Application composition: theme and navigation only.
class CampusApp extends StatelessWidget {
  const CampusApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Objetos perdidos y encontrados',
    theme: AppTheme.light,
    routerConfig: appRouter,
  );
}
