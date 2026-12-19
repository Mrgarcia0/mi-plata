/// Environment variables injected at compile time with `--dart-define`.
///
/// Real values are never written in the code. When the variables are missing
/// the app still runs, it just does not initialize Supabase.
abstract final class Env {
  /// Supabase project URL.
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Supabase public (anon) key.
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Whether both Supabase variables are defined.
  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
