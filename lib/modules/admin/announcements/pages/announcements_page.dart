import '../models/announcement.dart';
import 'package:flutter/material.dart';
import '../../../../data/services/app_services.dart';
import '../../../../shared/widgets/admin_data_panel.dart';
import '../../../../shared/widgets/module_placeholder.dart';
import '../../../../shared/widgets/operation_error.dart';

/// Announcement CRUD; public home reads only published documents.
class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({super.key});
  Future<void> edit(
    BuildContext context,
    VoidCallback reload, {
    Announcement? document,
  }) async {
    final title = TextEditingController(text: document?.title ?? '');
    final body = TextEditingController(text: document?.body ?? '');
    final form = GlobalKey<FormState>();
    var busy = false;
    String? error;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(document == null ? 'Nuevo anuncio' : 'Editar anuncio'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 480,
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: title,
                      maxLength: 120,
                      decoration: const InputDecoration(labelText: 'Título'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Escribe un título.'
                          : null,
                    ),
                    TextFormField(
                      controller: body,
                      maxLength: 3000,
                      maxLines: 5,
                      decoration: const InputDecoration(labelText: 'Contenido'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Escribe el contenido.'
                          : null,
                    ),
                    if (error != null) Text(error!),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (!form.currentState!.validate()) return;
                      setState(() => busy = true);
                      try {
                        await AppServices.current!.admin.saveAnnouncement(
                          id: document?.id,
                          title: title.text.trim(),
                          body: body.text.trim(),
                          publishedAt: document?.publishedAt,
                        );
                        if (context.mounted) Navigator.pop(context);
                        reload();
                      } catch (e) {
                        setState(() {
                          busy = false;
                          error = operationError(e);
                        });
                      }
                    },
              child: const Text('Publicar'),
            ),
          ],
        ),
      ),
    );
    // Dialog routes finish their closing animation before disposing controllers.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    title.dispose();
    body.dispose();
  }

  Future<void> remove(
    BuildContext context,
    String id,
    VoidCallback reload,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar anuncio'),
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
    if (confirmed != true) return;
    try {
      await AppServices.current!.admin.deleteAnnouncement(id);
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
    if (services == null) {
      return const ModulePlaceholder(title: 'Anuncios académicos');
    }
    return AdminDataPanel<List<Announcement>>(
      title: 'Anuncios académicos',
      load: () => services.admin.announcements(),
      builder: (context, snapshot, reload) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilledButton(
            onPressed: () => edit(context, reload),
            child: const Text('Crear anuncio'),
          ),
          if (snapshot.isEmpty) const Text('Todavía no hay anuncios.'),
          for (final doc in snapshot)
            Card(
              child: ListTile(
                title: Text(doc.title),
                subtitle: Text(doc.body),
                onTap: () => edit(context, reload, document: doc),
                trailing: IconButton(
                  tooltip: 'Eliminar anuncio',
                  onPressed: () => remove(context, doc.id, reload),
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
