import 'package:flutter/material.dart';
import '../../../../shared/theme/user_theme.dart';

/// Introduction and publication intents with parent-supplied actions.
class HeroSection extends StatelessWidget {
  const HeroSection({required this.onLost, required this.onFound, super.key});
  final VoidCallback onLost;
  final VoidCallback onFound;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'UN PUNTO DE ENCUENTRO PARA TU CAMPUS',
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 1.8,
          fontWeight: FontWeight.w700,
          color: UserTheme.muted,
        ),
      ),
      const SizedBox(height: 20),
      LayoutBuilder(
        builder: (context, constraints) => Text(
          '¿Perdiste algo?\nTe ayudamos a encontrarlo.',
          style: TextStyle(
            fontSize: constraints.maxWidth < 600 ? 34 : 48,
            height: 1.12,
            letterSpacing: -1.5,
            fontWeight: FontWeight.w700,
            color: UserTheme.navy,
          ),
        ),
      ),
      const SizedBox(height: 20),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: const Text(
          'Un espacio para conectar a quienes perdieron un objeto con '
          'quienes lo encontraron dentro de la universidad.',
          style: TextStyle(fontSize: 16, height: 1.7, color: UserTheme.muted),
        ),
      ),
      const SizedBox(height: 24),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          FilledButton.icon(
            onPressed: onLost,
            icon: const Icon(Icons.search, size: 18),
            label: const Text('Perdí un objeto'),
          ),
          OutlinedButton.icon(
            onPressed: onFound,
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: const Text('Encontré un objeto'),
          ),
        ],
      ),
    ],
  );
}
