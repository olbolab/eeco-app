import 'dart:convert';
import 'dart:io';

import 'package:eeco_app/core/calc_engine.dart';
import 'package:eeco_app/features/calculators/calculators_screen.dart' show nowSlot;
import 'package:eeco_app/features/calculators/qi_day_card.dart';
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// «Поточна Ці дня»: те саме визначення й ті самі приклади (знімки Олега 25–29.12.2026), що на сервері (QiOfDayCalculatorTest.php).
Map<String, dynamic> _def() => jsonDecode(File('test/fixtures/qi_of_day.json').readAsStringSync()) as Map<String, dynamic>;

Widget _host(Widget child) => MaterialApp(
      locale: const Locale('uk'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  test('Dart engine passes every embedded test case (parity with PHP)', () {
    final d = _def();
    final cases = (d['test_cases'] as List).cast<Map>();
    expect(cases.length, greaterThanOrEqualTo(14));
    for (final c in cases) {
      final run = CalcEngine.run(d, Map<String, dynamic>.from(c['input'] as Map));
      for (final e in (c['expect'] as Map).entries) {
        expect(run.at(e.key as String), e.value, reason: '${c['input']} ${e.key}');
      }
    }
  });

  test('five consecutive days from the director screenshots: code and card colour', () {
    const days = {
      '2026-12-25': ('S10B10', 'water'),
      '2026-12-26': ('S1B11', 'wood'),
      '2026-12-27': ('S2B12', 'wood'),
      '2026-12-28': ('S3B1', 'fire'),
      '2026-12-29': ('S4B2', 'fire'),
    };
    for (final e in days.entries) {
      final run = CalcEngine.run(_def(), {'date': e.key, 'time': '12:00'});
      expect(qiDayCode(run.at('result.stem_number'), run.at('result.branch_number')), e.value.$1, reason: e.key);
      expect(run.at('result.stem_element'), e.value.$2, reason: e.key);
    }
  });

  testWidgets('card shows code, Stem/Branch and characters for 25.12.2026', (tester) async {
    final run = CalcEngine.run(_def(), {'date': '2026-12-25', 'time': '21:30'});
    await tester.pumpWidget(_host(QiDayCard(run: run, output: const {'id': 'result', 'display': 'qi_day_card'})));
    expect(find.text('S10B10'), findsOneWidget);
    expect(find.text('Guǐ Yǒu'), findsOneWidget);
    expect(find.text('癸酉'), findsOneWidget);
  });

  test('lunar palaces: Elena examples, leap year from 1 March, palace weekday on every date', () {
    final d = _def();
    var run = CalcEngine.run(d, {'date': '2026-12-26', 'time': '12:00'});
    expect(run.at('result.lunar_palace'), 17);
    expect(lunarCellText(run.at('result.lunar_men')), 'LU9');
    expect(lunarCellText(run.at('result.lunar_women')), 'CO11');
    expect(run.at('result.lunar_skq'), 3);
    expect(lunarCellText(run.at('result.lunar_skq_men')), 'LIV3');
    expect(lunarCellText(run.at('result.lunar_skq_women')), 'GB34');
    run = CalcEngine.run(d, {'date': '2000-08-17', 'time': '12:00'});
    expect(run.at('result.lunar_palace'), 22);
    expect(lunarCellText(run.at('result.lunar_men')), 'HT9, HG9');
    expect(CalcEngine.run(d, {'date': '2000-01-01', 'time': '12:00'}).at('result.lunar_palace'), 17);
    expect(CalcEngine.run(d, {'date': '2000-03-01', 'time': '12:00'}).at('result.lunar_palace'), 21);
    expect(CalcEngine.run(d, {'date': '1919-12-31', 'time': '12:00'}).at('result.lunar_palace'), isNull);
    for (var t = DateTime.utc(1920, 1, 1); !t.isAfter(DateTime.utc(2050, 12, 31)); t = t.add(const Duration(days: 1))) {
      final iso = '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
      // DateTime.weekday: 1 = Monday … 7 = Sunday; у таблиці 0 = неділя … 6 = субота.
      expect(CalcEngine.run(d, {'date': iso, 'time': '12:00'}).at('result.lunar_weekday'), t.weekday % 7, reason: iso);
    }
  });

  test('lunar cell text keeps the labels of the poster', () {
    expect(lunarCellText({'label': 'LUO YIN', 'points': ['LIV5', 'GB40'], 'yuan': true}), 'LUO YIN: LIV5, GB40 · YUAN');
    expect(lunarCellText(null), '—');
  });

  testWidgets('card shows palace, SKQ and points for men and women', (tester) async {
    final run = CalcEngine.run(_def(), {'date': '2026-12-26', 'time': '12:00'});
    await tester.pumpWidget(_host(QiDayCard(run: run, output: const {'id': 'result', 'display': 'qi_day_card'})));
    expect(find.text('Місячні палаці'), findsOneWidget);
    expect(find.text('Палац 17'), findsOneWidget);
    expect(find.text('SKQ 3'), findsOneWidget);
    expect(find.text('Чоловіки: LU9'), findsOneWidget);
    expect(find.text('Жінки: CO11'), findsOneWidget);
    expect(find.text('Чоловіки: LIV3'), findsOneWidget);
    expect(find.text('Жінки: GB34'), findsOneWidget);
  });

  test('card tint is a light shade of the element colour', () {
    for (final el in qiDayElementColors.keys) {
      expect(qiDayTint(el).computeLuminance(), greaterThan(0.6), reason: el);
    }
  });

  test('slot choice: 13 slots, GB split at midnight, "now" picks the slot that contains the time', () {
    final slot = ((_def()['inputs'] as List).cast<Map>()).firstWhere((i) => i['id'] == 'time');
    final options = slot['options'] as List;
    expect(slot['default'], 'now_slot');
    expect(options.length, 13);
    expect((options.first as Map)['label'], '00:00–01:00 GB');
    expect((options.last as Map)['label'], '23:00–00:00 GB');
    expect(nowSlot(options, '00:30'), '00:00');
    expect(nowSlot(options, '01:00'), '01:00');
    expect(nowSlot(options, '02:59'), '01:00');
    expect(nowSlot(options, '21:30'), '21:00');
    expect(nowSlot(options, '23:30'), '23:00');
    for (final o in options.cast<Map>()) {
      final run = CalcEngine.run(_def(), {'date': '2026-12-25', 'time': o['value']});
      expect((o['label'] as String).endsWith('${run.at('active.meridian')}'), true, reason: '${o['value']}');
    }
  });
}
