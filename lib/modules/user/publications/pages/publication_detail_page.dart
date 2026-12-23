import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/services/app_services.dart';
import '../../../../domain/models/publication.dart';
import '../../../../shared/widgets/operation_error.dart';
import '../../../../shared/widgets/publication_image.dart';

/// Read a single document; owner actions are also checked by server rules.
class PublicationDetailPage extends StatefulWidget {
  const PublicationDetailPage({required this.id, super.key});
  final String id;
  @override
  State<PublicationDetailPage> createState() => _PublicationDetailPageState();
}

class _PublicationDetailPageState extends State<PublicationDetailPage> {
  late Future<Publication?> future = AppServices.current!.publications.findById(
    widget.id,
  );
  bool busy = false;
  String? error;
  Future<void> resolve() async {
    setState(() => busy = true);
    try {
      await AppServices.current!.publications.moderate(
        widget.id,
        PublicationStatus.resolved,
      );
      if (mounted) {
        setState(
          () => future = AppServices.current!.publications.findById(widget.id),
        );
      }
    } catch (e) {
      if (mounted) setState(() => error = operationError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> remove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar publicación'),
        content: const Text('Esta acción elimina el registro y su fotografía.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      await AppServices.current!.publications.delete(widget.id);
      if (mounted) context.go('/user/publications');
    } catch (e) {
      if (mounted) setState(() => error = operationError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Publication?>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(operationError(snapshot.error!)),
              TextButton(
                onPressed: () => context.go('/user/home'),
                child: const Text('Volver al inicio'),
              ),
            ],
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      final item = snapshot.data;
      if (item == null) {
        return const Center(child: Text('Publicación no encontrada.'));
      }
      final owner = AppServices.current!.auth.uid == item.authorId;
      return SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextButton(
                    onPressed: () => context.go('/user/home'),
                    child: const Text('Volver al inicio'),
                  ),
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  if (item.imageBase64.isNotEmpty)
                    SizedBox(
                      height: 320,
                      child: PublicationImage(
                        encoded: item.imageBase64,
                        label: item.title,
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    '${item.kind == PublicationKind.lost ? 'Perdido' : 'Encontrado'} · '
                    '${item.category} · ${_status(item.status)}',
                  ),
                  const SizedBox(height: 12),
                  Text('Lugar: ${item.place}'),
                  Text(
                    'Fecha: ${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}',
                  ),
                  const SizedBox(height: 16),
                  SelectableText(item.description),
                  const SizedBox(height: 24),
                  SelectableText('Contacto: ${item.contact}'),
                  TextButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: item.contact),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Contacto copiado.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copiar contacto'),
                  ),
                  const Text(
                    'La plataforma facilita el contacto y no custodia objetos.',
                  ),
                  if (owner) ...[
                    const Divider(height: 40),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        OutlinedButton(
                          onPressed: busy
                              ? null
                              : () => context.go(
                                  '/user/publications/${item.id}/edit',
                                ),
                          child: const Text('Editar'),
                        ),
                        if (item.status == PublicationStatus.approved)
                          FilledButton(
                            onPressed: busy ? null : resolve,
                            child: const Text('Marcar como resuelto'),
                          ),
                        TextButton(
                          onPressed: busy ? null : remove,
                          child: const Text('Eliminar'),
                        ),
                      ],
                    ),
                  ],
                  if (error != null) Text(error!),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
  String _status(PublicationStatus status) => switch (status) {
    PublicationStatus.pending => 'Pendiente de revisión',
    PublicationStatus.approved => 'Activo',
    PublicationStatus.rejected => 'No aprobado',
    PublicationStatus.resolved => 'Resuelto',
  };
}
