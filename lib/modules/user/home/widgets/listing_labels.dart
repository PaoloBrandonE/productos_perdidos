import '../../../../domain/models/publication.dart';

/// Consistent Spanish labels for shared publication states.
String kindLabel(PublicationKind kind) =>
    kind == PublicationKind.lost ? 'Perdido' : 'Encontrado';
String statusLabel(PublicationStatus status) => switch (status) {
  PublicationStatus.pending => 'Pendiente de revisión',
  PublicationStatus.approved => 'Activo',
  PublicationStatus.rejected => 'No aprobado',
  PublicationStatus.resolved => 'Resuelto',
};
String shortDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';
