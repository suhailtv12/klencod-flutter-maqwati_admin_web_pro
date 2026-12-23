/// إعدادات الربط المباشر بين لوحة التحكم ومنصة مقوتي عبر Supabase
class SupabaseConfig {
  static const String projectUrl = 'https://rprrxsvslepniepygiid.supabase.co';
  static const String publishableKey =
      'sb_publishable_eLN4bddj85rXqNZU1LGwUQ_Knvv7tpH';

  static const String restUrl = '$projectUrl/rest/v1';

  static Map<String, String> get headers => {
        'apikey': publishableKey,
        'Authorization': 'Bearer $publishableKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  static bool get isConfigured =>
      projectUrl.trim().isNotEmpty && publishableKey.trim().isNotEmpty;
}
