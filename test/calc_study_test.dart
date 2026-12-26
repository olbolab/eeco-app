import 'package:eeco_app/core/calc_engine.dart';
import 'package:eeco_app/features/study/study_screen.dart';
import 'package:eeco_app/l10n/app_localizations_uk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

// Вымышленное определение (как в серверных тестах): настоящие алгоритмы поставляет колледж.
Map<String, dynamic> def({String status = 'published', List<Map<String, dynamic>>? steps}) => {
      'code': 'demo',
      'title': 'Demo',
      'inputs': [{'id': 'time', 'type': 'time', 'default': 'now'}],
      'tables': {
        'clock': {'rows': [{'from': '03:00', 'to': '05:00', 'meridian': 'AAA'}, {'from': '23:00', 'to': '01:00', 'meridian': 'BBB'}]},
        'pts': {'rows': [{'meridian': 'AAA', 'tonify': 'P1'}, {'meridian': 'BBB', 'tonify': 'P3'}]},
      },
      'steps': steps ??
          [
            {'op': 'time_to_slot', 'in': r'$time', 'table': 'clock', 'out': 'active'},
            {'op': 'lookup', 'table': 'pts', 'key': {'meridian': r'$active.meridian'}, 'out': 'p'},
            {'op': 'collect', 'out': 'result', 'fields': {'tonify': r'$p.tonify'}},
            {'op': 'explain', 'key': 'k', 'args': {'m': r'$active.meridian'}},
          ],
      'outputs': [
        {'id': 'active', 'type': 'meridian', 'display': 'clock_highlight'},
        {'id': 'result.tonify', 'type': 'point', 'link': 'atlas'},
      ],
      'texts': {'k': {'en': 'Active: {m}'}},
    };

Map<String, (int, Object?)> routes(Map<String, dynamic> d, {String status = 'published'}) => {
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /calculators': (200, {'data': [{'code': 'demo', 'version': '1.0.0', 'status': status, 'title': 'Demo'}]}),
      'GET /calculators/demo': (200, {'code': 'demo', 'version': '1.0.0', 'status': status, 'title': 'Demo', 'definition': d}),
      'GET /atlas/points/P1?lang=uk': (200, {'code': 'P1', 'name': 'Тестова', 'location': 'x'}),
      'GET /me/study': (200, {
        'level': 2,
        'hours_total': 24,
        'hours_counting_from': '2026-12-11',
        'items': [
          {'seminar_id': 3, 'title': 'Практик', 'type': 'practitioner', 'city': 'Київ', 'starts_at': '2026-12-20T10:00:00+02:00', 'hours': 24, 'status': 'visited', 'archive': false, 'certificate': 'C-1'},
          {'seminar_id': 2, 'title': 'Базовий', 'type': 'basic', 'city': 'Львів', 'starts_at': '2022-05-01T10:00:00+02:00', 'hours': 30, 'status': 'visited', 'archive': true, 'certificate': null},
          {'seminar_id': 4, 'title': 'Спеціаліст', 'type': 'specialist', 'city': null, 'starts_at': '2027-02-01T10:00:00+02:00', 'hours': 40, 'status': 'wait', 'archive': false, 'certificate': null},
        ],
      }),
    };

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  test('level title: number only when it is above zero; hidden level position gives no title', () {
    final l = AppLocalizationsUk();
    expect(levelTitle(2, 2, l), 'Рівень 2');
    expect(levelTitle(1, 3, l), 'Рівень 3'); // номер для відображення з сервера
    expect(levelTitle(1, 0, l), isNull); // рівень у схованій позиції: «Рівень 0» не показуємо
    expect(levelTitle(0, null, l), l.studyLevelNone);
  });

  group('CalcEngine (mirror of the server engine)', () {
    test('runs steps and wraps midnight', () {
      final r = CalcEngine.run(def(), {'time': '00:30'});
      expect(r.at('active.meridian'), 'BBB');
      expect(r.at('result.tonify'), 'P3');
      expect(r.explain.single.key, 'k');
      expect(CalcEngine.run(def(), {'time': '04:00'}).at('active.meridian'), 'AAA');
      expect(CalcEngine.run(def(), {'time': '12:00'}).at('active'), isNull);
      expect(CalcEngine.run(def(), {'time': 'oops'}).at('active'), isNull);
    });

    test('out-of-range time is rejected (24:00, 12:60), not wrapped', () {
      expect(CalcEngine.run(def(), {'time': '24:00'}).at('active'), isNull);
      expect(CalcEngine.run(def(), {'time': '03:60'}).at('active'), isNull);
      expect(CalcEngine.run(def(), {'time': '23:59'}).at('active.meridian'), 'BBB');
    });

    test('unknown operation is reported, not executed', () {
      expect(() => CalcEngine.run(def(steps: [{'op': 'eval', 'code': 'x'}]), {}), throwsA(isA<UnsupportedCalcOp>()));
    });
  });

  testWidgets('empty calculators list explains that approval is pending', (t) async {
    phone(t);
    final a = FakeAdapter({...routes(def()), 'GET /calculators': (200, {'data': []})});
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/calculators')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('calc-empty')), findsOneWidget);
  });

  testWidgets('bioclock tile opens calculator: dial, active meridian, point link; draft shows banner', (t) async {
    phone(t);
    final a = FakeAdapter(routes(def(), status: 'draft'));
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/calculators')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('calc:demo')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('calc-banner')), findsOneWidget); // не утверждён колледжем
    expect(find.byKey(const Key('dial')), findsOneWidget);
    expect(find.byKey(const Key('calc-active')), findsOneWidget);
    expect(find.byKey(const Key('input:time')), findsOneWidget);
  });

  testWidgets('students never see the technical version of a calculator', (t) async {
    phone(t);
    final a = FakeAdapter(routes(def(), status: 'published'));
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/calculators')));
    await t.pumpAndSettle();
    expect(find.textContaining('1.0.0'), findsNothing);
    await t.tap(find.byKey(const Key('calc:demo')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('calc-version')), findsNothing);
    expect(find.textContaining('1.0.0'), findsNothing);
  });

  testWidgets('enum input renders as chips; element outputs show localized names', (t) async {
    phone(t);
    final d = {
      'code': 'demo',
      'title': 'Demo',
      'inputs': [
        {
          'id': 'element',
          'type': 'enum',
          'default': 'wood',
          'label': {'uk': 'Елемент', 'en': 'Element'},
          'options': [
            {'value': 'wood', 'label': {'uk': 'Дерево', 'en': 'Wood'}},
            {'value': 'fire', 'label': {'uk': 'Вогонь', 'en': 'Fire'}},
          ],
        },
      ],
      'tables': {
        'w': {'rows': [{'element': 'wood', 'generates': 'fire'}, {'element': 'fire', 'generates': 'earth'}]},
      },
      'steps': [
        {'op': 'lookup', 'table': 'w', 'key': {'element': r'$element'}, 'out': 'rel'},
        {'op': 'collect', 'out': 'result', 'fields': {'generates': r'$rel.generates'}},
      ],
      'outputs': [
        {'id': 'result.generates', 'type': 'element', 'label': {'uk': 'Породжує', 'en': 'Generates'}},
      ],
    };
    final a = FakeAdapter(routes(d, status: 'draft'));
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/calculators')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('calc:demo')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('opt:element:wood')), findsOneWidget);
    expect(find.text('Породжує'), findsOneWidget);
    expect(find.text('Вогонь'), findsNWidgets(2)); // чип і значення результату
    await t.tap(find.byKey(const Key('opt:element:fire')));
    await t.pumpAndSettle();
    expect(find.text('Земля'), findsOneWidget); // немає такої опції в чипах: назва елемента мовою інтерфейсу, а не код
  });

  testWidgets('published calculator has no draft banner; unsupported op asks to update the app', (t) async {
    phone(t);
    final a = FakeAdapter(routes(def(steps: [{'op': 'eval'}])));
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/calculators')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('calc:demo')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('calc-banner')), findsNothing);
    expect(find.byKey(const Key('calc-update')), findsOneWidget);
  });

  testWidgets('"My studies": level, confirmed hours, archive marked, certificate only after attendance', (t) async {
    phone(t);
    final a = FakeAdapter(routes(def()));
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/study')));
    await t.pumpAndSettle();
    expect(find.text('Рівень 2'), findsOneWidget);
    expect(find.text('Підтверджені години: 24'), findsOneWidget);
    expect(find.textContaining('Години рахуються з'), findsOneWidget);
    expect(find.textContaining('Сертифікат C-1'), findsOneWidget);
    expect(find.textContaining('Архів'), findsOneWidget); // старая запись помечена
    expect(find.textContaining('Записаний'), findsOneWidget);
  });

  testWidgets('"My studies": education card shows program, level and hours against the norms; fractional hours do not crash', (t) async {
    phone(t);
    final r = routes(def());
    r['GET /me/study'] = (200, {
      'level': 2,
      'hours_total': 8.67,
      'hours_counting_from': null,
      'items': [],
      'program': {
        'id': 1, 'name': 'Остеопатія', 'level': {'position': 2, 'name': 'Базовий рівень'}, 'next_level': null, 'next_ready': false,
        'norms': {'total': 1600, 'practice': 900, 'supervision': 300},
      },
      'card': {
        'exams': [
          {'id': 1, 'kind': 'exam', 'name': 'Анатомія', 'status': 'passed', 'score': 82, 'topic': null},
          {'id': 2, 'kind': 'diploma', 'name': 'Дипломна робота', 'status': 'pending', 'score': null, 'topic': 'Тема: тест'},
        ],
        'hours': {
          'total_done': 8.67,
          'percent': 0.5,
          'categories': {
            'theory': {'done': 5, 'norm': null, 'percent': null},
            'practice': {'done': 3.67, 'norm': 900, 'percent': 0.4},
            'supervision': {'done': 0, 'norm': 300, 'percent': 0},
            'self_practice': {'done': 0, 'norm': null, 'percent': null},
            'diploma': {'done': 0, 'norm': null, 'percent': null},
            'unclassified': {'done': 0, 'norm': null, 'percent': null},
          },
        },
      },
    });
    await t.pumpWidget(appWith(FakeAdapter(r), token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/study')));
    await t.pumpAndSettle();
    expect(find.text('Остеопатія · Базовий рівень'), findsOneWidget);
    expect(find.text('Підтверджені години: 8.7'), findsOneWidget);
    expect(find.text('3.7 з 900 год'), findsOneWidget);
    expect(find.text('5 год'), findsOneWidget);   // теорія без норми: лише години
    expect(find.byKey(const Key('edu-overall')), findsOneWidget);
    expect(find.text('Складено · 82'), findsOneWidget);
    expect(find.text('Очікує'), findsOneWidget);
    expect(find.text('Тема: тест'), findsOneWidget);
  });
}
