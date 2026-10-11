import '../../config/supabase_config.dart';

/// Future Supabase adapter entry point. Never opens a connection at this stage.
/// TODO: wire SDK initialization and inject clients when features are approved.
class SupabaseService {
  const SupabaseService(this.config);
  final SupabaseConfig config;
  bool get isConfigured => config.isConfigured;
}
