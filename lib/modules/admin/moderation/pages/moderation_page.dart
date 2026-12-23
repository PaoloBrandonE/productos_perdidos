import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/services/app_services.dart';
import '../../../../domain/models/publication.dart';
import '../../../../shared/widgets/admin_data_panel.dart';
import '../../../../shared/widgets/module_placeholder.dart';
import '../../../../shared/widgets/operation_error.dart';

/// Bounded moderation queue with server-enforced administrator permissions.
class ModerationPage extends StatelessWidget {
  const ModerationPage({super.key});
  Future<void> change(
    BuildContext context,
    Publication item,
    PublicationStatus status,
    VoidCallback reload,
  ) async {
    try {
      await AppServices.current!.publications.moderate(item.id, status);
      reload();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(operationError(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServices.current;
    if (services == null) return const ModulePlaceholder(title: 'Moderación');
    return AdminDataPanel<List<Publication>>(
      title: 'Moderación',
      load: services.publications.reviewQueue,
      builder: (context, items, reload) {
        if (items.isEmpty) return const Text('No hay publicaciones.');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Se muestran las últimas 100 publicaciones.'),
            for (final item in items)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text('${item.place} · ${item.status.name}'),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          TextButton(
                            onPressed: () =>
                                context.go('/user/publications/${item.id}'),
                            child: const Text('Ver detalle'),
                          ),
                          if (item.status == PublicationStatus.pending) ...[
                            FilledButton(
                              onPressed: () => change(
                                context,
                                item,
                                PublicationStatus.approved,
                                reload,
                              ),
                              child: const Text('Aprobar'),
                            ),
                            OutlinedButton(
                              onPressed: () => change(
                                context,
                                item,
                                PublicationStatus.rejected,
                                reload,
                              ),
                              child: const Text('Rechazar'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
