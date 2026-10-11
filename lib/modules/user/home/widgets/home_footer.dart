import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/theme/user_theme.dart';

/// Footer navigation and custody notice.
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Divider(color: UserTheme.border),
      const SizedBox(height: 28),
      Wrap(
        spacing: 48,
        runSpacing: 20,
        children: [
          const ConstrainedBoxContent(),
          Wrap(
            spacing: 12,
            children: [
              TextButton(
                onPressed: () => context.go('/user/home'),
                child: const Text('Inicio'),
              ),
              TextButton(
                onPressed: () => context.go('/user/home?explore=true'),
                child: const Text('Explorar objetos'),
              ),
              TextButton(
                onPressed: () => context.go('/user/history'),
                child: const Text('Historial'),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 24),
      const Text(
        'La plataforma únicamente facilita el contacto entre usuarios '
        'y no custodia objetos.',
        style: TextStyle(fontSize: 12, color: UserTheme.muted),
      ),
      const SizedBox(height: 32),
    ],
  );
}

class ConstrainedBoxContent extends StatelessWidget {
  const ConstrainedBoxContent({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Campus Encuentra',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: UserTheme.navy,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Objetos perdidos y encontrados.\n'
          'Conectamos a la comunidad universitaria.',
        ),
      ],
    ),
  );
}
