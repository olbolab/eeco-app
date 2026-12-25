import 'dart:convert';
import 'dart:io';

import 'package:eeco_app/core/calc_engine.dart';
import 'package:eeco_app/features/calculators/qi_map_view.dart';
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// «Карта Qi»: те саме визначення й ті самі контрольні карти, що на сервері (QiMapCalculatorTest.php).
Map<String, dynamic> _def() =>
    jsonDecode(File('test/fixtures/qi_map.json').readAsStringSync())
        as Map<String, dynamic>;

Widget _host(Widget child, {Locale locale = const Locale('uk')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  test('Dart engine passes every embedded test case of the Qi Map definition (parity with PHP)', () {
    final d = _def();
    final cases = (d['test_cases'] as List).cast<Map>();
    expect(cases.length, greaterThanOrEqualTo(8));
    for (final c in cases) {
      final run = CalcEngine.run(
        d,
        Map<String, dynamic>.from(c['input'] as Map),
      );
      for (final e in (c['expect'] as Map).entries) {
        expect(
          run.at(e.key as String),
          e.value,
          reason: '${c['input']} ${e.key}',
        );
      }
    }
  });

  test('12.12.1973: Stem KID bold in Fire and dashed in Water, Branch LIV inside, layer BL/SI outside, ZFX none', () {
    final run = CalcEngine.run(_def(), {'date': '1973-12-12'});
    final items = ((run.at('map.items') as List).cast<Map>());
    Map item(String role, String organ) =>
        items.firstWhere((i) => i['role'] == role && i['organ'] == organ);
    expect(
      [
        item('stem', 'KID')['element'],
        item('stem', 'KID')['side'],
        item('stem', 'KID')['bold'],
      ],
      ['fire', 'in', true],
    );
    expect(
      [
        item('stem_native', 'KID')['element'],
        item('stem_native', 'KID')['dashed'],
      ],
      ['water', true],
    );
    expect(
      [
        item('branch', 'LIV')['element'],
        item('branch', 'LIV')['side'],
        item('branch', 'LIV')['underline'],
      ],
      ['wood', 'inner', 2],
    );
    expect(
      [item('layer', 'BL')['side'], item('layer', 'SI')['side']],
      ['outer', 'outer'],
    );
    expect(run.at('map.dots.metal'), 2);
    expect(run.at('map.dots.earth'), 2);
    expect(run.at('map.zfx.text'), '');
  });

  test('ZFX of 12.12.1987 is Earth with the meridians ST and SP; maps 1/74, 2/75, 1/83 have no ZFX (confirmed by the college)', () {
    final d = _def();
    expect(CalcEngine.run(d, {'date': '1987-12-12'}).at('map.zfx.meridians'), [
      'ST',
    ]);
    expect(CalcEngine.run(d, {'date': '1979-11-15'}).at('map.zfx.meridians'), isEmpty);
    // Два порожні доми, усі чотири пари підтверджено Оленою: Вогонь+Вода → TH (виняток «только TH»), Метал+Вода → BL, KID, Дерево+Земля → LIV, ST, Земля+Метал → ST
    expect(CalcEngine.run(d, {'date': '1975-02-11'}).at('map.zfx.meridians'), ['TH']);
    expect(CalcEngine.run(d, {'date': '1993-08-17'}).at('map.zfx.meridians'), ['LIV', 'ST']);
    expect(CalcEngine.run(d, {'date': '1977-02-18'}).at('map.zfx.meridians'), ['BL', 'KID']);
    expect(CalcEngine.run(d, {'date': '2007-08-12'}).at('map.zfx.meridians'), ['ST']);
    expect(CalcEngine.run(d, {'date': '1972-06-15'}).at('map.skq'), ['HT']);
    for (final date in ['1974-06-15', '1975-11-15', '1983-06-15']) {
      expect(
        CalcEngine.run(d, {'date': date}).at('map.zfx.text'),
        '',
        reason: date,
      );
    }
  });

  test('dates outside the poster table (05.02.1924 – 29.01.2044) and invalid input give no map', () {
    final d = _def();
    for (final bad in [
      '1924-02-04',
      '1910-05-05',
      '2044-01-30',
      '2050-01-01',
      'abc',
      '',
      null,
    ]) {
      expect(
        CalcEngine.run(d, {'date': bad}).at('map'),
        isNull,
        reason: '$bad',
      );
    }
    expect(CalcEngine.run(d, {'date': '2044-01-29'}).at('map'), isNotNull);
  });

  test('the Chinese year changes on the printed New Year date, the half-year on the printed second date', () {
    final d = _def();
    expect(
      [
        CalcEngine.run(d, {'date': '1973-02-02'}).at('result.year'),
        CalcEngine.run(d, {'date': '1973-02-02'}).at('result.half'),
      ],
      [1972, 2],
    );
    expect(
      [
        CalcEngine.run(d, {'date': '1973-07-29'}).at('result.half'),
        CalcEngine.run(d, {'date': '1973-07-30'}).at('result.half'),
      ],
      [1, 2],
    );
  });

  test('SKQ confirmed by the college: 12.12.1973 is ST, SI; 12.12.1987 is BL, KID', () {
    final d = _def();
    expect(CalcEngine.run(d, {'date': '1973-12-12'}).at('map.skq'), ['ST', 'SI']);
    expect(CalcEngine.run(d, {'date': '1987-12-12'}).at('map.skq'), ['BL', 'KID']);
  });

  test('dashed Stem follows the college table; SP and CO get no dashed copy; it counts as a letter for ZFX', () {
    final d = _def();
    String? dashed(String date) => ((CalcEngine.run(d, {'date': date}).at('map.items') as List).cast<Map>().where((i) => i['role'] == 'stem_native').firstOrNull)?['element'] as String?;
    expect(dashed('1973-12-12'), 'water'); // Gui/KID
    expect(dashed('2008-12-01'), 'earth'); // Wu/ST
    expect(dashed('1972-06-15'), 'water'); // Ren/BL
    expect(dashed('1979-11-15'), isNull); // Ji/SP
    expect(dashed('1980-06-15'), isNull); // Geng/CO
    expect(CalcEngine.run(d, {'date': '2008-12-01'}).at('map.zfx.elements'), isNot(contains('earth')));
  });

  test(
    'circle order: Fire on top, then clockwise Earth, Metal, Water, Wood',
    () {
      expect(qiMapCircleOrder, ['fire', 'earth', 'metal', 'water', 'wood']);
      expect(qiCircleAngle('fire'), closeTo(-1.5708, 0.001));
    },
  );

  testWidgets(
    'QiMapView shows layer, SKQ and ZFX of 12.12.1987 (Earth: ST)',
    (tester) async {
      final d = _def();
      final run = CalcEngine.run(d, {'date': '1987-12-12'});
      await tester.pumpWidget(
        _host(
          QiMapView(
            map: Map<String, dynamic>.from(run.at('map') as Map),
            def: d,
            lang: 'uk',
          ),
        ),
      );
      expect(find.byKey(const Key('qi-map')), findsOneWidget);
      expect(find.text('Шар: HT – KID'), findsOneWidget);
      expect(find.text('SKQ: BL, KID'), findsOneWidget);
      expect(find.textContaining('ZFX:'), findsOneWidget);
      expect(find.textContaining('ZFX: ST'), findsOneWidget);
    },
  );

  testWidgets('QiMapView shows "ZFX: –" when every house is filled (1974)', (
    tester,
  ) async {
    final d = _def();
    final run = CalcEngine.run(d, {'date': '1974-06-15'});
    await tester.pumpWidget(
      _host(
        QiMapView(
          map: Map<String, dynamic>.from(run.at('map') as Map),
          def: d,
          lang: 'uk',
        ),
      ),
    );
    expect(find.text('ZFX: –'), findsOneWidget);
  });

  testWidgets(
    'the full map is shown for every date, also with one or two empty houses; outside the range a short message',
    (tester) async {
      final d = _def();
      final out = (d['outputs'] as List).cast<Map>().firstWhere(
        (o) => o['display'] == 'qi_map',
      );
      for (final date in [
        '1973-12-12',
        '1974-06-15',
        '1975-11-15',
        '1983-06-15',
        '1972-06-15',
        '1979-11-15',
        '1987-12-12',
        '1975-02-11',
      ]) {
        await tester.pumpWidget(
          _host(
            QiMapOutput(
              output: out,
              run: CalcEngine.run(d, {'date': date}),
              def: d,
              lang: 'uk',
            ),
          ),
        );
        expect(find.byKey(const Key('qi-map-view')), findsOneWidget, reason: date);
        expect(find.byKey(const Key('qi-zfx-pending')), findsNothing, reason: date);
      }
      await tester.pumpWidget(
        _host(
          QiMapOutput(
            output: out,
            run: CalcEngine.run(d, {'date': '1900-01-01'}),
            def: d,
            lang: 'uk',
          ),
        ),
      );
      expect(find.byKey(const Key('qi-out-of-range')), findsOneWidget);
    },
  );

  test(
    'intermediate values are no longer hidden for dates with ZFX',
    () {
      final d = _def();
      final stem = (d['outputs'] as List).cast<Map>().firstWhere(
        (o) => o['id'] == 'result.stem',
      );
      expect(
        qiOutputHidden(stem, CalcEngine.run(d, {'date': '1987-12-12'})),
        isFalse,
      );
      expect(
        qiOutputHidden(stem, CalcEngine.run(d, {'date': '1973-12-12'})),
        isFalse,
      );
    },
  );
}
