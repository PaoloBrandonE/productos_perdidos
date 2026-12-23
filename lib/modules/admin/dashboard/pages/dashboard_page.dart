import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/services/app_services.dart';
import '../../../../shared/widgets/module_placeholder.dart';

/// Administrative entry with links to independent modules.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    if (AppServices.current == null) {
      return const ModulePlaceholder(title: 'Dashboard');
    }
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            const Text('Gestiona publicaciones y anuncios de la comunidad.'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final item in const [
                  ('Moderación', '/admin/moderation'),
                  ('Estadísticas', '/admin/statistics'),
                  ('Anuncios académicos', '/admin/announcements'),
                  ('Supervisión de errores', '/admin/errors'),
                  ('Volver al inicio', '/user/home'),
                ])
                  OutlinedButton(
                    onPressed: () => context.go(item.$2),
                    child: Text(item.$1),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
