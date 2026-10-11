/// Coordinated shared publication contract; no persistence serialization yet.
enum PublicationKind { lost, found }

enum PublicationStatus { pending, approved, rejected, resolved }

class Publication {
  const Publication({
    required this.id,
    required this.authorId,
    required this.title,
    required this.description,
    required this.kind,
    required this.status,
    required this.createdAt,
    this.imagePaths = const [],
  });
  final String id;
  final String authorId;
  final String title;
  final String description;
  final PublicationKind kind;
  final PublicationStatus status;
  final DateTime createdAt;
  final List<String> imagePaths;
}
