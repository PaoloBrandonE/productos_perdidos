import 'package:flutter/material.dart';
import '../../../../shared/widgets/module_placeholder.dart';

/// Entry screen for the statistics module; contains no data access.
class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ModulePlaceholder(title: 'Estadísticas');
}
