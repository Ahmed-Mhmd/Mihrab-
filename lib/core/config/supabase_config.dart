class SupabaseConfig {
  SupabaseConfig._();

  static const String url = 'https://kjnellrciqdhbdofkajm.supabase.co';
  static const String anonKey = 'sb_publishable_UhQDaEoXzMI-yu35EUZ-xg_poiEh6yC';

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
