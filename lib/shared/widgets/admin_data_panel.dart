import 'package:flutter/material.dart';
import 'operation_error.dart';

/// Shared async presentation, with retry, empty and loading states.
class AdminDataPanel<T> extends StatefulWidget {
  const AdminDataPanel({
    required this.title,
    required this.load,
    required this.builder,
    super.key,
  });
  final String title;
  final Future<T> Function() load;
  final Widget Function(BuildContext, T, VoidCallback) builder;
  @override
  State<AdminDataPanel<T>> createState() => _AdminDataPanelState<T>();
}

class _AdminDataPanelState<T> extends State<AdminDataPanel<T>> {
  late Future<T> future = widget.load();
  void reload() => setState(() => future = widget.load());
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 16,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              IconButton(
                tooltip: 'Actualizar',
                onPressed: reload,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FutureBuilder<T>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Column(
                  children: [
                    Text(operationError(snapshot.error!)),
                    TextButton(
                      onPressed: reload,
                      child: const Text('Reintentar'),
                    ),
                  ],
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return widget.builder(context, snapshot.data as T, reload);
            },
          ),
        ],
      ),
    ),
  );
}
