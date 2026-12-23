import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../data/services/app_services.dart';
import '../../../shared/theme/user_theme.dart';
import '../../../shared/widgets/operation_error.dart';

/// Email/password access, registration and recovery through the auth adapter.
class LoginPage extends StatefulWidget {
  const LoginPage({this.next, super.key});
  final String? next;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false, busy = false;
  String? error;
  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    final service = AppServices.current?.auth;
    if (service == null) {
      setState(() => error = 'Firebase no está conectado.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (register) {
        await service.register(name.text, email.text, password.text);
      } else {
        await service.signIn(email.text, password.text);
      }
      if (!mounted) return;
      final next = widget.next;
      context.go(
        next != null &&
                (next.startsWith('/user/') ||
                    (next.startsWith('/admin/') && service.isAdmin))
            ? next
            : '/user/home',
      );
    } catch (e) {
      if (mounted) setState(() => error = operationError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> recover() async {
    if (!email.text.contains('@')) {
      setState(() => error = 'Escribe tu correo para recuperar la contraseña.');
      return;
    }
    final service = AppServices.current?.auth;
    if (service == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await service.resetPassword(email.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Si el correo está registrado, recibirás un enlace de recuperación.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => error = operationError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: UserTheme.data,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Autenticación'),
        leading: IconButton(
          tooltip: 'Volver al inicio',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/user/home'),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      register ? 'Crear cuenta' : 'Iniciar sesión',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                    if (register) ...[
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(labelText: 'Nombre'),
                        maxLength: 80,
                        validator: (value) =>
                            value == null || value.trim().length < 2
                            ? 'Escribe tu nombre.'
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(labelText: 'Correo'),
                      maxLength: 160,
                      validator: (value) =>
                          value == null ||
                              !RegExp(
                                r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                              ).hasMatch(value.trim())
                          ? 'Escribe un correo válido.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: password,
                      obscureText: true,
                      autofillHints: [
                        register
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                      ),
                      validator: (value) =>
                          value == null || value.length < (register ? 8 : 1)
                          ? (register
                                ? 'Usa al menos 8 caracteres.'
                                : 'Escribe tu contraseña.')
                          : null,
                    ),
                    const SizedBox(height: 20),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(error!, semanticsLabel: 'Error: $error'),
                      ),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: Text(
                        busy
                            ? 'Procesando…'
                            : register
                            ? 'Registrarme'
                            : 'Entrar',
                      ),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              register = !register;
                              error = null;
                              form.currentState?.reset();
                            }),
                      child: Text(
                        register ? 'Ya tengo una cuenta' : 'Crear una cuenta',
                      ),
                    ),
                    if (!register)
                      TextButton(
                        onPressed: busy ? null : recover,
                        child: const Text('Olvidé mi contraseña'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
