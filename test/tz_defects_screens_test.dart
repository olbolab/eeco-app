import 'package:eeco_app/core/api.dart';
import 'package:eeco_app/core/theme.dart';
import 'package:eeco_app/features/profile/notification_settings_screen.dart';
import 'package:eeco_app/l10n/app_localizations_uk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('усі обовʼязкові категорії сповіщень мають назву', () {
    final l = AppLocalizationsUk();
    for (final c in ['schedule_change', 'seminar_cancelled', 'waitlist_promoted', 'registration_confirmed', 'system']) {
      expect(notificationCategoryLabel(l, c), isNot(c));
    }
  });

  test('відмову сервера не повторюють, збій мережі — повторюють', () {
    expect(apiRetry(0, ApiException(404, 'http_404')), isNull);
    expect(apiRetry(0, ApiException(0, 'network')), isNotNull);
  });

  test('вкладки в синій шапці мають білі підписи', () {
    for (final t in [eecoTheme(), eecoDarkTheme()]) {
      expect(t.tabBarTheme.labelColor, Colors.white);
    }
  });
}
