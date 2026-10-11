import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/navigation_item.dart';
import 'home/routes.dart';
import 'publications/routes.dart';
import 'search/routes.dart';
import 'history/routes.dart';
import 'profile/routes.dart';

/// Aggregates public module routes; central routing stays unchanged.
final List<RouteBase> userRoutes = [
  ...homeRoutes,
  ...publicationsRoutes,
  ...searchRoutes,
  ...historyRoutes,
  ...profileRoutes,
];

/// Visual destinations for this shell.
const userNavigation = [
  NavigationItem('Inicio', '/user/home', Icons.home),
  NavigationItem('Publicaciones', '/user/publications', Icons.article),
  NavigationItem('Buscador', '/user/search', Icons.search),
  NavigationItem('Historial', '/user/history', Icons.history),
  NavigationItem('Perfil', '/user/profile', Icons.person),
];
