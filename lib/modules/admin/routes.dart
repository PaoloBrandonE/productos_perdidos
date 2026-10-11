import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/navigation_item.dart';
import 'dashboard/routes.dart';
import 'moderation/routes.dart';
import 'statistics/routes.dart';
import 'announcements/routes.dart';
import 'errors/routes.dart';

/// Aggregates public module routes; central routing stays unchanged.
final List<RouteBase> adminRoutes = [
  ...dashboardRoutes,
  ...moderationRoutes,
  ...statisticsRoutes,
  ...announcementsRoutes,
  ...errorsRoutes,
];

/// Visual destinations for this shell.
const adminNavigation = [
  NavigationItem('Dashboard', '/admin/dashboard', Icons.dashboard),
  NavigationItem('Moderación', '/admin/moderation', Icons.fact_check),
  NavigationItem('Estadísticas', '/admin/statistics', Icons.bar_chart),
  NavigationItem('Anuncios académicos', '/admin/announcements', Icons.campaign),
  NavigationItem(
    'Supervisión de errores',
    '/admin/errors',
    Icons.error_outline,
  ),
];
