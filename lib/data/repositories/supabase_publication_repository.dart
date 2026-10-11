import '../../domain/repositories/publication_repository.dart';

/// Future PostgreSQL adapter. Intentionally abstract until queries are defined.
/// TODO: implement PublicationRepository with an injected Supabase client.
abstract class SupabasePublicationRepository implements PublicationRepository {}
