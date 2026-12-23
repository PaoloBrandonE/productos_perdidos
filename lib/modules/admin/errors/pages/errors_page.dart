import 'package:flutter/material.dart';
import '../models/error_report.dart';
import '../../../../data/services/app_services.dart';
import '../../../../shared/widgets/admin_data_panel.dart';
import '../../../../shared/widgets/module_placeholder.dart';
import '../../../../shared/widgets/operation_error.dart';

/// Administrator review of sanitized reports through the data adapter.
class ErrorsPage extends StatelessWidget {
  const ErrorsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final services = AppServices.current;
    if (services == null) {
      return const ModulePlaceholder(title: 'Supervisión de errores');
    }
    return AdminDataPanel<List<ErrorReport>>(
      title: 'Supervisión de errores',
      load: services.admin.reports,
      builder: (context, reports, reload) => Column(
        children: [
          if (reports.isEmpty) const Text('No hay reportes de errores.'),
          for (final report in reports)
            ListTile(
              title: Text(report.summary),
              subtitle: Text(report.reviewed ? 'Revisado' : 'Pendiente'),
              trailing: report.reviewed
                  ? null
                  : TextButton(
                      onPressed: () async {
                        try {
                          await services.admin.reviewError(report.id);
                          reload();
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(operationError(e))),
                            );
                          }
                        }
                      },
                      child: const Text('Marcar revisado'),
                    ),
            ),
        ],
      ),
    );
  }
}
