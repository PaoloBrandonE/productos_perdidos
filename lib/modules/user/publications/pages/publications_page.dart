import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/services/app_services.dart';
import '../../../../domain/models/publication.dart';
import '../../../../shared/widgets/module_placeholder.dart';
import '../../../../shared/widgets/operation_error.dart';

/// Owner's publications loaded from Firestore, with edit and detail actions.
class PublicationsPage extends StatefulWidget {
  const PublicationsPage({this.history = false, super.key});
  final bool history;
  @override
  State<PublicationsPage> createState() => _PublicationsPageState();
}

class _PublicationsPageState extends State<PublicationsPage> {
  late Future<List<Publication>> future = load();
  Future<List<Publication>> load() {
    final services = AppServices.current;
    if (services?.auth.uid == null) return Future.value([]);
    return services!.publications.history(services.auth.uid!);
  }

  @override
  Widget build(BuildContext context) {
    if (AppServices.current == null) {
      return ModulePlaceholder(
        title: widget.history ? 'Historial' : 'Publicaciones',
      );
    }
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 20,
                  runSpacing: 12,
                  children: [
                    Text(
                      widget.history ? 'Historial' : 'Mis publicaciones',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    FilledButton.icon(
                      onPressed: () => context.go('/user/publications/new'),
                      icon: const Icon(Icons.add),
                      label: const Text('Publicar objeto'),
                    ),
                    IconButton(
                      tooltip: 'Actualizar',
                      onPressed: () => setState(() => future = load()),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FutureBuilder<List<Publication>>(
                  future: future,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Column(
                        children: [
                          Text(operationError(snapshot.error!)),
                          TextButton(
                            onPressed: () => setState(() => future = load()),
                            child: const Text('Reintentar'),
                          ),
                        ],
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.data!.isEmpty) {
                      return const Text('Aún no tienes publicaciones.');
                    }
                    return Column(
                      children: snapshot.data!
                          .map(
                            (item) => Card(
                              child: ListTile(
                                title: Text(item.title),
                                subtitle: Text(
                                  '${item.place} · ${_status(item.status)}',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () =>
                                    context.go('/user/publications/${item.id}'),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _status(PublicationStatus status) => switch (status) {
    PublicationStatus.pending => 'Pendiente de revisión',
    PublicationStatus.approved => 'Activo',
    PublicationStatus.rejected => 'No aprobado',
    PublicationStatus.resolved => 'Resuelto',
  };
}
