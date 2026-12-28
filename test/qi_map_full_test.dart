import 'dart:convert';
import 'dart:io';

import 'package:eeco_app/core/calc_engine.dart';
import 'package:eeco_app/features/calculators/qi_four_pillars_card.dart';
import 'package:eeco_app/features/calculators/qi_day_card.dart' show qiDayElementColors;
import 'package:eeco_app/features/calculators/qi_star_diagram.dart';
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// «Повна карта Qi»: те саме визначення й ті самі приклади (Олена, 26–27.12.2026), що на сервері (QiMapFullCalculatorTest.php).
Map<String, dynamic> _def() => jsonDecode(File('test/fixtures/qi_map_full.json').readAsStringSync()) as Map<String, dynamic>;

Widget _host(Widget child) => MaterialApp(
      locale: const Locale('uk'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'atlas_disclaimer_accepted': true}));

  test('Dart engine passes every embedded test case (parity with PHP)', () {
    final d = _def();
    final cases = (d['test_cases'] as List).cast<Map>();
    expect(cases.length, greaterThanOrEqualTo(10));
    for (final c in cases) {
      final run = CalcEngine.run(d, Map<String, dynamic>.from(c['input'] as Map));
      for (final e in (c['expect'] as Map).entries) {
        expect(run.at(e.key as String), e.value, reason: '${c['input']} ${e.key}');
      }
    }
  });

  test('summer time and calendar-date shift come from the tz table', () {
    final summer = CalcEngine.run(_def(), {'date': '1999-07-15', 'time': '12:00', 'place': 'kharkiv'});
    expect([summer.at('result.offset'), summer.at('result.dst'), summer.at('result.corrected_time')], [180, 60, '11:25']);
    final east = CalcEngine.run(_def(), {'date': '1999-01-01', 'time': '00:10', 'place': 'vladivostok'});
    expect([east.at('result.corrected_date'), east.at('result.corrected_time')], ['1998-12-31', '22:58']);
    final late = CalcEngine.run(_def(), {'date': '1999-03-23', 'time': '22:50', 'place': 'kharkiv'});
    expect([late.at('result.day_date'), late.at('result.day_stem'), late.at('result.hour_stem')], ['1999-03-24', 'Yi', 'Bing']);
  });

  test('place search finds a city in any language', () {
    final rows = (((_def()['tables'] as Map)['qi_places'] as Map)['rows'] as List).cast<Map>();
    expect(filterPlaces(rows, 'харк').map((r) => r['id']), ['kharkiv']);
    expect(filterPlaces(rows, 'KYIV').map((r) => r['id']), ['kyiv']);
    expect(filterPlaces(rows, '').length, rows.length);
  });

  testWidgets('card shows the four pillars of the 24.03.1999 example', (tester) async {
    final d = _def();
    final run = CalcEngine.run(d, {'date': '1999-03-24', 'time': '00:20', 'place': 'kharkiv'});
    await tester.pumpWidget(_host(FourPillarsCard(run: run, output: const {'id': 'result'}, def: d, lang: 'uk')));
    expect(find.byKey(const Key('pillar:year:stem')), findsOneWidget);
    expect((tester.widget(find.byKey(const Key('pillar:year:stem'))) as Text).data, 'Jǐ');
    expect((tester.widget(find.byKey(const Key('pillar:hour:stem'))) as Text).data, 'Bǐng');
    expect((tester.widget(find.byKey(const Key('pillar:hour:branch'))) as Text).data, 'Zǐ');
    expect(find.textContaining('00:45'), findsOneWidget);
    expect(find.byKey(const Key('qi-star')), findsOneWidget);
    expect(find.byKey(const Key('qi-star-dots')), findsOneWidget);
  });

  test('star diagram marks for the book example 14.10.1938 (diagram 232): stems by top element, branches by organ element', () {
    final r = CalcEngine.run(_def(), {'date': '1938-10-14', 'time': '16:00'}).at('result') as Map;
    final got = {for (final m in qiStarMarks(r)) '${m.ring}:${m.element}:${qiOrganLabel(m.organ)}${m.branch ? '_' : ''}'};
    expect(got, {'0:fire:St', '0:metal:Lu_', '1:wood:Bl', '1:fire:Hg_', '2:earth:Sp', '2:metal:Co_', '3:wood:Bl', '3:water:Bl_'});
    final dots = {for (final m in qiStarDotMarks(r)) '${m.ring}:${m.element}'};
    expect(dots, {'0:earth', '0:wood', '1:metal', '1:earth', '2:fire', '2:wood', '3:metal'});
    // Стовбур Xin (LU): крапка дерево (Олена, 28.12.2026)
    final xin = CalcEngine.run(_def(), {'date': '1941-06-01', 'time': '12:00'}).at('result') as Map;
    expect(xin['year_stem_dot'], 'wood');
    // без часу три кола
    final r3 = CalcEngine.run(_def(), {'date': '1938-10-14'}).at('result') as Map;
    expect(qiStarMarks(r3).map((m) => m.ring).toSet(), {0, 1, 2});
  });

  test('text and dots stay readable on every element colour (contrast at least 4.5:1)', () {
    for (final fill in qiDayElementColors.values) {
      final ink = qiInkOn(fill);
      final a = fill.computeLuminance() + 0.05, b = ink.computeLuminance() + 0.05;
      expect((a > b ? a / b : b / a), greaterThanOrEqualTo(4.5), reason: '$fill');
    }
  });

  testWidgets('without time the hour pillar is empty and a note says so', (tester) async {
    final d = _def();
    final run = CalcEngine.run(d, {'date': '1973-12-12'});
    await tester.pumpWidget(_host(FourPillarsCard(run: run, output: const {'id': 'result'}, def: d, lang: 'uk')));
    expect(find.byKey(const Key('pillar:hour:empty')), findsOneWidget);
    expect(find.byKey(const Key('four-pillars-note')), findsOneWidget);
  });

  testWidgets('screen: pick a place from the searchable list and clear it again', (t) async {
    t.view.physicalSize = const Size(390, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = FakeAdapter({
      'GET /me': (200, {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /calculators/qi_map_full': (200, {'code': 'qi_map_full', 'version': '0.1.0-draft', 'status': 'published', 'title': 'Повна карта Qi', 'definition': _def()}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/calculators/qi_map_full'));
    // Визначення понад 50 КБ Dio розбирає в окремому isolate (поза годинником тесту): чекаємо по-справжньому.
    for (var i = 0; i < 30 && find.byKey(const Key('input:date')).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pumpAndSettle();
    expect(find.byKey(const Key('input:date')), findsOneWidget);
    expect(find.byKey(const Key('input:time')), findsOneWidget);
    expect(find.byKey(const Key('input:place')), findsOneWidget);
    await t.tap(find.byKey(const Key('input:place')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('place-search')), 'харк');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('place:kharkiv')), findsOneWidget);
    expect(find.byKey(const Key('place:kyiv')), findsNothing);
    await t.tap(find.byKey(const Key('place:kharkiv')));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('input:place')), matching: find.text('Харків')), findsOneWidget);
    await t.tap(find.byKey(const Key('clear:place')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('clear:place')), findsNothing);
  });
}
