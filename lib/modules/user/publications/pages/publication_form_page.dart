import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../data/services/app_services.dart';
import '../../../../data/services/publication_photo_service.dart';
import '../../../../domain/models/publication.dart';
import '../../../../shared/widgets/operation_error.dart';

/// Create/edit UI; writes and authorization stay in adapters and Firestore rules.
class PublicationFormPage extends StatefulWidget {
  const PublicationFormPage({this.id, this.type, super.key});
  final String? id;
  final String? type;
  @override
  State<PublicationFormPage> createState() => _PublicationFormPageState();
}

class _PublicationFormPageState extends State<PublicationFormPage> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController(),
      description = TextEditingController(),
      place = TextEditingController(),
      contact = TextEditingController();
  PublicationKind kind = PublicationKind.lost;
  String category = 'Otros', image = '';
  Publication? original;
  bool busy = false, loading = false, consent = false;
  String? error;
  @override
  void initState() {
    super.initState();
    kind = widget.type == 'found'
        ? PublicationKind.found
        : PublicationKind.lost;
    if (widget.id != null) load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final item = await AppServices.current!.publications.findById(widget.id!);
      if (!mounted) return;
      if (item == null || item.authorId != AppServices.current!.auth.uid) {
        setState(() => error = 'No puedes editar esta publicación.');
        return;
      }
      original = item;
      title.text = item.title;
      description.text = item.description;
      place.text = item.place;
      contact.text = item.contact;
      kind = item.kind;
      category = item.category;
      image = item.imageBase64;
      consent = true;
    } catch (e) {
      if (mounted) setState(() => error = operationError(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> pick() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      var source = ImageSource.gallery;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final selected = await showModalBottomSheet<ImageSource>(
          context: context,
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Tomar fotografía'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Elegir de la galería'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
        if (selected == null || !mounted) return;
        source = selected;
      }
      final encoded = await PublicationPhotoService.instance.pick(source);
      if (mounted && encoded != null) setState(() => image = encoded);
    } catch (e) {
      if (mounted) setState(() => error = operationError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    if (!consent) {
      setState(() => error = 'Confirma que el contacto será público.');
      return;
    }
    final services = AppServices.current!;
    if (services.auth.uid == null) {
      context.go('/auth/login');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final id = widget.id ?? services.publications.newId();
      await services.publications.save(
        Publication(
          id: id,
          authorId: services.auth.uid!,
          title: title.text.trim(),
          description: description.text.trim(),
          kind: kind,
          status: PublicationStatus.pending,
          createdAt: original?.createdAt ?? DateTime.now(),
          place: place.text.trim(),
          category: category,
          contact: contact.text.trim(),
          imageBase64: image,
        ),
      );
      if (mounted) context.go('/user/publications/$id');
    } catch (e) {
      AppServices.current?.report('publication-save-failed');
      if (mounted) setState(() => error = operationError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(
    TextEditingController controller,
    String label,
    int max, {
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      maxLength: max,
      maxLines: lines,
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Completa este campo.' : null,
    ),
  );
  @override
  void dispose() {
    title.dispose();
    description.dispose();
    place.dispose();
    contact.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (widget.id != null && original == null) {
      return Center(child: Text(error ?? 'Publicación no disponible.'));
    }
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.id == null
                        ? 'Publicar objeto'
                        : 'Editar publicación',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Las publicaciones nuevas y los cambios se revisan antes de aparecer en el inicio.',
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<PublicationKind>(
                    initialValue: kind,
                    decoration: const InputDecoration(labelText: 'Tipo'),
                    items: const [
                      DropdownMenuItem(
                        value: PublicationKind.lost,
                        child: Text('Perdí un objeto'),
                      ),
                      DropdownMenuItem(
                        value: PublicationKind.found,
                        child: Text('Encontré un objeto'),
                      ),
                    ],
                    onChanged: busy
                        ? null
                        : (value) => setState(() => kind = value!),
                  ),
                  const SizedBox(height: 16),
                  field(title, 'Título', 100),
                  field(description, 'Descripción', 2000, lines: 4),
                  field(place, 'Lugar del campus', 120),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    items:
                        const [
                              'Tecnología',
                              'Accesorios',
                              'Documentos',
                              'Ropa',
                              'Otros',
                            ]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                    onChanged: busy
                        ? null
                        : (value) => setState(() => category = value!),
                  ),
                  const SizedBox(height: 16),
                  field(contact, 'Contacto público (correo o teléfono)', 160),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: consent,
                    onChanged: busy
                        ? null
                        : (value) => setState(() => consent = value ?? false),
                    title: const Text(
                      'Acepto mostrar este contacto a los visitantes.',
                    ),
                  ),
                  if (PublicationPhotoService.instance.recovered != null)
                    OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              image = PublicationPhotoService.instance
                                  .takeRecovered()!;
                            }),
                      icon: const Icon(Icons.restore),
                      label: const Text('Usar fotografía recuperada'),
                    ),
                  if (PublicationPhotoService.instance.recoveryFailed)
                    const Text(
                      'No pudimos recuperar la fotografía anterior. Puedes elegirla otra vez.',
                    ),
                  if (image.isNotEmpty) ...[
                    Image.memory(
                      base64Decode(image),
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                    TextButton(
                      onPressed: busy ? null : () => setState(() => image = ''),
                      child: const Text('Quitar imagen'),
                    ),
                  ],
                  OutlinedButton.icon(
                    onPressed: busy ? null : pick,
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('Elegir fotografía'),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'JPEG, PNG o WebP de hasta 5 MB. Se reduce y guarda en base64.',
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(error!),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: busy ? null : save,
                    child: Text(busy ? 'Guardando…' : 'Enviar a revisión'),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => context.go('/user/publications'),
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
