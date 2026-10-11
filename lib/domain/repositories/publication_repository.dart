import '../models/publication.dart';

/// Shared contract; coordinate changes with public and administrative teams.
abstract interface class PublicationRepository {
  Future<List<Publication>> search({String? query, PublicationKind? kind});
  Future<List<Publication>> history(String authorId);
  Future<Publication?> findById(String id);
  Future<void> save(Publication publication);
  Future<void> moderate(String id, PublicationStatus status);
}
