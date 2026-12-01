class SupabaseConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured {
    return supabaseUrl.isNotEmpty && publishableKey.isNotEmpty;
  }
}
