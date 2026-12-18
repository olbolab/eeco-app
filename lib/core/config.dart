/// Значения задаются при сборке: `--dart-define-from-file=env.dev.json` (см. eeco-spec/config/mobile).
class AppConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000/api/v1');
  /// Браузерна версія для тестування на iPhone (PWA). Лише тест: плашка «тестова збірка», без push, без офлайн-копій.
  static const webTest = bool.fromEnvironment('WEB_TEST');
  static const defaultLocale = String.fromEnvironment('DEFAULT_LOCALE', defaultValue: 'uk');
}
