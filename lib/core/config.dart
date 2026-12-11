/// Значения задаются при сборке: `--dart-define-from-file=env.dev.json` (см. eeco-spec/config/mobile).
class AppConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000/api/v1');
  static const defaultLocale = String.fromEnvironment('DEFAULT_LOCALE', defaultValue: 'uk');
}
