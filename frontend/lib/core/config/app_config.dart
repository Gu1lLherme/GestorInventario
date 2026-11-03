abstract final class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://insthydbqeelwtgnmxyj.supabase.co',
  );
  static const supabaseKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_ue2vAnDGukP_9-JqHa5DEQ_olBPxMnO',
  );

  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseKey.trim().isNotEmpty;
}
