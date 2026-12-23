import 'package:flutter/material.dart';

import '../../../../data/services/app_services.dart';

import '../../../../shared/widgets/admin_data_panel.dart';
import '../../../../shared/widgets/module_placeholder.dart';

/// Server count aggregations, without downloading base64 photographs.
class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final services = AppServices.current;
    if (services == null) return const ModulePlaceholder(title: 'Estadísticas');
    return AdminDataPanel<List<int>>(
      title: 'Estadísticas',
      load: services.admin.counts,
      builder: (context, counts, reload) => Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          for (var index = 0; index < counts.length; index++)
            SizedBox(
              width: 210,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        [
                          'Pendientes',
                          'Activas',
                          'Rechazadas',
                          'Resueltas',
                        ][index],
                      ),
                      Text(
                        '${counts[index]}',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
