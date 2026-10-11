/// Sanitized report contract; exclude credentials and personal information.
class ErrorReport {
  const ErrorReport({
    required this.id,
    required this.summary,
    required this.occurredAt,
    required this.reviewed,
  });
  final String id;
  final String summary;
  final DateTime occurredAt;
  final bool reviewed;
}
