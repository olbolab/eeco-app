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
    expect(cases.length, greaterThanOrEqualTo(8));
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
