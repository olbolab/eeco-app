import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

// Вымышленные данные: настоящий медицинский контент поставляет заказчик.
Map<String, (int, Object?)> routes({bool empty = false}) => {
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /atlas/meridians?lang=uk': (200, {'data': empty ? [] : [{'code': 'XX', 'element': 'wood', 'name': 'Тестовий меридіан', 'points': 2}]}),
      'GET /atlas/points?lang=uk&meridian=XX': (200, {'data': [{'code': 'XX-7', 'name': 'Сьома тестова', 'pinyin': 'ceshi qi', 'hanzi': '测七'}]}),
      'GET /atlas/points?lang=uk&q=ceshi': (200, {'data': [{'code': 'XX-7', 'name': 'Сьома тестова', 'pinyin': 'ceshi qi'}]}),
      'GET /atlas/points?lang=uk&q=zzz': (200, {'data': []}),
      'GET /atlas/points/XX-7?lang=uk': (200, {'code': 'XX-7', 'name': 'Сьома тестова', 'pinyin': 'ceshi qi', 'location': 'Текст-заглушка локалізації', 'method': null, 'element': 'wood'}),
    };

Future<void> openAtlas(WidgetTester t, FakeAdapter a) async {
  t.view.physicalSize = const Size(390, 844); // размер телефона: все плитки главной видны
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(appWith(a, token: 'tok'));
  await t.pumpAndSettle();
  await t.tap(find.byKey(const Key('tile:/atlas')));
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('empty atlas: disclaimer once, then "content is being prepared"', (t) async {
    final a = FakeAdapter(routes(empty: true));
    await openAtlas(t, a);
    expect(find.text('Навчальний матеріал'), findsOneWidget);
    await t.tap(find.byKey(const Key('disclaimer-accept')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('atlas-empty')), findsOneWidget);

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/atlas')));
    await t.pumpAndSettle();
    expect(find.text('Навчальний матеріал'), findsNothing); // повторно не показывается
  });

  testWidgets('browse meridian → point card; search; no results', (t) async {
    SharedPreferences.setMockInitialValues({'atlas_disclaimer_accepted': true});
    final a = FakeAdapter(routes());
    await openAtlas(t, a);
    expect(find.byKey(const Key('el:XX')), findsOneWidget); // кружок кольору елемента
    await t.tap(find.byKey(const Key('meridian:XX')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('point:XX-7')));
    await t.pumpAndSettle();
    expect(find.text('Текст-заглушка локалізації'), findsOneWidget);
    expect(find.text('Як знайти'), findsNothing); // пустые разделы не выводятся
    expect(find.byKey(const Key('element-chip:wood')), findsOneWidget);
    expect(find.text('Дерево'), findsOneWidget);

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('atlas-search')), 'ceshi');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('point:XX-7')), findsOneWidget);
    await t.enterText(find.byKey(const Key('atlas-search')), 'zzz');
    await t.pumpAndSettle();
    expect(find.text('Нічого не знайдено'), findsOneWidget);
  });

  test('all six locales are complete', () {
    final base = lookupAppLocalizations(const Locale('en'));
    expect(AppLocalizations.supportedLocales.map((e) => e.languageCode).toSet(), {'uk', 'ru', 'bg', 'en', 'cs', 'pl'});
    for (final loc in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(loc);
      for (final s in [l.loginTitle, l.tabHome, l.tabSeminars, l.tileAtlas, l.atlasEmpty, l.disclaimerText, l.offlineBanner, l.captureBlocked, l.logout]) {
        expect(s.trim(), isNotEmpty, reason: loc.languageCode);
      }
      expect(l.seatsLeft(3), contains('3'), reason: loc.languageCode);
      expect(l.atlasPointsCount(5), contains('5'), reason: loc.languageCode);
      if (loc.languageCode != 'en') expect(l.tabSeminars, isNot(base.tabSeminars), reason: loc.languageCode);
    }
  });

  testWidgets('switching language in profile to Russian translates the interface (bg, cs, pl are hidden until checked)', (t) async {
    final a = FakeAdapter(routes());
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.person_outline).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Українська'));
    await t.pumpAndSettle();
    expect(find.text('Polski'), findsNothing);
    expect(find.text('Čeština'), findsNothing);
    expect(find.text('Български'), findsNothing);
    await t.tap(find.text('Русский').last);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Выйти'), 100); // список профілю довший за екран тесту
    expect(find.text('Выйти'), findsOneWidget);
  });
}
