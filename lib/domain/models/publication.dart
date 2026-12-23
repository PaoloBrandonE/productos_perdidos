/// Coordinated shared publication contract for user and administrative modules.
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
    this.place = '',
    this.category = 'Otros',
    this.contact = '',
    this.imageBase64 = '',
  });
  final String id;
  final String authorId;
  final String title;
  final String description;
  final PublicationKind kind;
  final PublicationStatus status;
  final DateTime createdAt;
  final List<String> imagePaths;
  final String place;
  final String category;
  final String contact;
  final String imageBase64;
}
