import 'dart:convert';
import 'dart:io';

import 'package:eeco_app/core/calc_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// «Профилактика на ДР или дату»: тот же JSON и те же тест-кейсы, что на сервере (BirthdayCalculatorTest.php).
Map<String, dynamic> load() => jsonDecode(File('test/fixtures/birthday_prophylaxis.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  test('all embedded test cases of the definition pass in the client engine', () {
    final def = load();
    final cases = (def['test_cases'] as List).cast<Map>();
    expect(cases.length, greaterThanOrEqualTo(30));
    for (final c in cases) {
      final run = CalcEngine.run(def, Map<String, dynamic>.from(c['input'] as Map));
      for (final e in (c['expect'] as Map).entries) {
        expect(run.at(e.key as String), e.value, reason: '${c['input']} ${e.key}');
      }
    }
  });

  test('Oleg example 1.01.2024: 60 + 1 = 61 -> 1 = Jia Zi, empty cell, four points', () {
    final r = CalcEngine.run(load(), {'date': '2024-01-01'});
    expect([r.at('result.year_num'), r.at('result.day_num'), r.at('result.n'), r.at('result.stem'), r.at('result.branch')], [60, 1, 1, 'Jia', 'Zi']);
    expect(r.at('result.cell'), isNull);
    expect(r.at('result.ke_stem'), 'Gb-38');
    expect(r.at('result.sheng_stem'), 'TH-1');
  });

  test('leap-year shift starts on 1 March; Feb 29 itself is not shifted', () {
    final def = load();
    expect(CalcEngine.run(def, {'date': '2024-02-29'}).at('result.leap_shift'), 0);
    expect(CalcEngine.run(def, {'date': '2024-03-01'}).at('result.leap_shift'), 1);
    expect(CalcEngine.run(def, {'date': '2023-03-01'}).at('result.leap_shift'), 0);
  });

  test('DD.MM.YYYY input works; out-of-range and invalid dates give no result', () {
    final def = load();
    expect(CalcEngine.run(def, {'date': '12.10.1985'}).at('result.n'), 21);
    for (final bad in ['1899-12-31', '2051-01-01', '2023-02-29', 'abc', '', null]) {
      expect(CalcEngine.run(def, {'date': bad}).at('result.point'), isNull, reason: '$bad');
    }
  });

  test('empty-cell chain, variant B: 12.12.1987 (Yi/Wei) -> step 3, Ht-3', () {
    final r = CalcEngine.run(load(), {'date': '1987-12-12'});
    expect(r.at('result.point'), 'Ht-3');
    expect(r.at('result.step'), 3);
  });

  test('add_mod wraps into 1..mod and rejects non-integers', () {
    Map<String, dynamic> d(List terms) => {
          'inputs': [],
          'steps': [
            {'op': 'add_mod', 'terms': terms, 'mod': 60, 'out': 'n'}
          ]
        };
    expect(CalcEngine.run(d([60, 0]), {}).at('n'), 60);
    expect(CalcEngine.run(d([60, 1]), {}).at('n'), 1);
    expect(CalcEngine.run(d([60, 60, 1]), {}).at('n'), 1);
    expect(CalcEngine.run(d([60, null]), {}).at('n'), isNull);
  });
}
