/// Значения задаются при сборке: `--dart-define-from-file=env.dev.json` (см. eeco-spec/config/mobile).
class AppConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000/api/v1');
  /// Браузерна версія для тестування на iPhone (PWA). Лише тест: плашка «тестова збірка», без push, без офлайн-копій.
  static const webTest = bool.fromEnvironment('WEB_TEST');
  /// Мова, якщо мови телефона застосунок не підтримує (ТЗ M0-2): англійська. Мову, обрану в профілі, це не змінює.
  /// Мови, перекладів яких коледж ще не перевірив (відповідь директора 24.12.2026): не пропонуються, переклади лишаються в застосунку.
  /// Щоб підключити мову, приберіть її код звідси.
  static const hiddenLocales = {'bg', 'cs', 'pl'};
  static const defaultLocale = String.fromEnvironment('DEFAULT_LOCALE', defaultValue: 'en');
}
