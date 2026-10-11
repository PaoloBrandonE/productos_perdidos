import 'package:flutter/material.dart';
import '../modules/admin/routes.dart';
import '../shared/widgets/responsive_shell.dart';

/// Visual shell for admin modules, with no business logic.
class AdminLayout extends StatelessWidget {
  const AdminLayout({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => ResponsiveShell(
    title: 'Administración',
    items: adminNavigation,
    child: child,
  );
}
