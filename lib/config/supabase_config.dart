/// Public client settings supplied by --dart-define-from-file.
/// Never use a service-role key in a Flutter Web application.
class SupabaseConfig {
  const SupabaseConfig({this.url = '', this.anonKey = ''});
  static const environment = SupabaseConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    anonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
  final String url;
  final String anonKey;
  bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
