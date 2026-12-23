import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/services/app_services.dart';
import '../../../../shared/widgets/module_placeholder.dart';
import '../../../../shared/widgets/operation_error.dart';

/// Profile editing and session actions via the authentication adapter.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final name = TextEditingController();
  bool busy = false;
  String? message;
  @override
  void initState() {
    super.initState();
    name.text = AppServices.current?.auth.profile?.displayName ?? '';
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (name.text.trim().length < 2 || name.text.trim().length > 80) {
      setState(() => message = 'El nombre debe tener entre 2 y 80 caracteres.');
      return;
    }
    setState(() => busy = true);
    try {
      await AppServices.current!.auth.updateName(name.text);
      if (mounted) setState(() => message = 'Perfil actualizado.');
    } catch (e) {
      if (mounted) setState(() => message = operationError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServices.current;
    if (services == null) return const ModulePlaceholder(title: 'Perfil');
    return ListenableBuilder(
      listenable: services.auth,
      builder: (context, child) => SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Mi perfil',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(services.auth.email),
                  const SizedBox(height: 16),
                  TextField(
                    controller: name,
                    maxLength: 80,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                  ),
                  FilledButton(
                    onPressed: busy ? null : save,
                    child: const Text('Guardar nombre'),
                  ),
                  if (message != null) Text(message!),
                  if (services.auth.isAdmin)
                    TextButton(
                      onPressed: () => context.go('/admin/dashboard'),
                      child: const Text('Administración'),
                    ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () async {
                            setState(() => busy = true);
                            try {
                              await services.auth.signOut();
                              if (context.mounted) context.go('/user/home');
                            } catch (e) {
                              if (mounted) {
                                setState(() => message = operationError(e));
                              }
                            } finally {
                              if (mounted) setState(() => busy = false);
                            }
                          },
                    child: const Text('Cerrar sesión'),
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
