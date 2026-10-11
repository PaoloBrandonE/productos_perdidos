import 'package:flutter/material.dart';
import '../../../../shared/widgets/module_placeholder.dart';

/// Entry screen for the errors module; contains no data access.
class ErrorsPage extends StatelessWidget {
  const ErrorsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ModulePlaceholder(title: 'Supervisión de errores');
}
