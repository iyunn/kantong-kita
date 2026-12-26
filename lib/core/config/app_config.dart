/// Konfigurasi build dari `--dart-define-from-file=env/prod.json` (ARCHITECTURE D-37).
///
/// Nilainya publik (URL project + publishable key) dan aman di aplikasi **hanya
/// karena RLS** (D-33). Secret key Supabase tidak pernah masuk ke sini.
class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  final String supabaseUrl;
  final String supabasePublishableKey;

  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// `null` bila aplikasi di-build tanpa file env (mis. di CI).
  static AppConfig? fromEnvironment() {
    if (_url.isEmpty || _publishableKey.isEmpty) return null;
    return const AppConfig(
      supabaseUrl: _url,
      supabasePublishableKey: _publishableKey,
    );
  }
}
