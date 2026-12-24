import 'dart:ui';

import 'package:eeco_app/core/locale.dart';
import 'package:eeco_app/features/library/lock_text.dart';
import 'package:eeco_app/features/seminars/seminars.dart';
import 'package:eeco_app/l10n/app_localizations_uk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('перший запуск бере мову телефона, а без підтримуваної — англійську', () {
    expect(deviceLocale([const Locale('ru', 'UA')]).languageCode, 'ru');
    expect(deviceLocale([const Locale('de', 'DE'), const Locale('uk', 'UA')]).languageCode, 'uk');
    // bg, cs, pl приховані до перевірки перекладів (відповідь директора 24.12.2026): телефон із такою мовою отримує англійську.
    expect(deviceLocale([const Locale('pl', 'PL')]).languageCode, 'en');
    expect(deviceLocale([const Locale('de', 'DE'), const Locale('cs', 'CZ')]).languageCode, 'en');
    // Жодна мова телефона не підтримується: англійська (рішення власника 23.12.2026).
    expect(deviceLocale([const Locale('de', 'DE')]).languageCode, 'en');
  });

  test('серверу йде вибрана мова, а без вибору — мова телефона', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await currentLocaleCode(), 'uk'); // мова «телефона» з flutter_test_config
    SharedPreferences.setMockInitialValues({'locale': 'bg'});
    expect(await currentLocaleCode(), 'bg');
  });

  test('ціна семінару: порожня й нульова не показуються', () async {
    await initializeDateFormatting();
    Seminar s(Object? amount) => Seminar.fromJson({'id': 1, 'title': 't', 'price': {'amount': amount, 'currency': 'UAH'}});
    expect(s('4500.00').priceText('en'), '4,500\u00a0UAH');
    expect(s(120.5).priceText('en'), '120.50\u00a0UAH');
    expect(s(0).priceText('en'), isNull);
    expect(s(null).priceText('en'), isNull);
  });

  test('закритий рівнем матеріал називає рівень', () {
    final l = AppLocalizationsUk();
    expect(levelLockText(l, 2), 'Доступно з рівня 2 (Практик)');
    expect(levelLockText(l, 5), 'Доступно з рівня 5');
  });
}
