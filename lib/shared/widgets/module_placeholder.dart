import 'package:flutter/material.dart';

/// Visible scaffold content for features awaiting implementation.
class ModulePlaceholder extends StatelessWidget {
  const ModulePlaceholder({required this.title, super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          const Text('Módulo preparado. Funcionalidad pendiente.'),
        ],
      ),
    ),
  );
}
