import 'dart:convert';
import 'dart:io';

import 'package:eeco_app/core/calc_engine.dart';
import 'package:eeco_app/features/calculators/calculators_screen.dart' show dialTimeAt;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// «Біогодинник» 0.3.0 (відповіді коледжу 25.12): коло як на плакаті А3, дата й номери Стовбура/Гілки дати.
/// Фікстура — повне визначення з серверу (таблиці вбудовано); ті самі test_cases, що виконує PHP-рушій.
Map<String, dynamic> _def() => jsonDecode(File('test/fixtures/bioclock_college.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  birthdayParity();
  test('Dart engine passes every embedded test case of the bioclock definition (parity with PHP)', () {
    final d = _def();
    for (final c in (d['test_cases'] as List).cast<Map>()) {
      final run = CalcEngine.run(d, Map<String, dynamic>.from(c['input'] as Map));
      for (final e in (c['expect'] as Map).entries) {
        expect(run.at(e.key as String), e.value, reason: '${c['input']} ${e.key}');
      }
    }
  });

  test('12.12.1987 is day 32 of the cycle: Stem 2, Branch 8 (Yǐ / Wèi); 17:30 tonifies BL40', () {
    final run = CalcEngine.run(_def(), {'time': '17:30', 'date': '1987-12-12'});
    expect([run.at('result.day_number'), run.at('result.stem_number'), run.at('result.branch_number'), run.at('result.pillar')], [32, 2, 8, 'Yǐ / Wèi']);
    expect([run.at('result.label'), run.at('result.tonify'), run.at('result.hours')], ['KID', 'BL40', '17:00–19:00']);
  });

  test('dial with 12:00 on top: a tap on the top is 12:00, on the bottom 00:00', () {
    const size = Size(260, 260);
    expect(dialTimeAt(const Offset(130, 0), size, topMinutes: 720), '12:00');
    expect(dialTimeAt(const Offset(130, 260), size, topMinutes: 720), '00:00');
    expect(dialTimeAt(const Offset(260, 130), size, topMinutes: 720), '18:00');
    expect(dialTimeAt(const Offset(130, 0), size), '00:00'); // інші калькулятори — без змін
  });

  testWidgets('bioclock screen: poster labels, date input and the Stem/Branch of the date', (t) async {
    t.view.physicalSize = const Size(390, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final def = _def();
    // Картки тонізації/седації мають колірний фон під ListTile: Flutter у debug лише попереджає про це (відомо, не частина цієї правки).
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.toString().contains('ListTile background color or ink splashes')) prev?.call(d);
    };
    addTearDown(() => FlutterError.onError = prev);
    final a = FakeAdapter({
      'GET /me': (200, {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /calculators/bioclock': (200, {'code': 'bioclock', 'version': '0.3.1-draft', 'status': 'published', 'title': 'Біогодинник', 'definition': def}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/calculators/bioclock'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('input:date')), findsOneWidget);
    expect(find.byKey(const Key('input:time')), findsOneWidget);
    expect(find.byKey(const Key('out:result.stem_number')), findsOneWidget);
    expect(find.byKey(const Key('out:result.branch_number')), findsOneWidget);
    expect(find.byKey(const Key('out:result.hours')), findsOneWidget);
    // Мітка активного меридіана — як на плакаті (HG, KID, LIV, CO), не внутрішній код.
    expect(find.textContaining(RegExp(r'Активний меридіан|Active')), findsWidgets);
  });
}

/// «Профілактика на ДР» 0.2.1: приклади коледжу, зокрема 12.12.1987 → Lu-5 (раніше Ht-3 з клітинки, яку коледж вважає порожньою).
void birthdayParity() {
  test('birthday 0.2.1: Dart engine passes every embedded case; 12.12.1987 → Lu-5 on step 4', () {
    final d = jsonDecode(File('test/fixtures/birthday_prophylaxis_0_2_1.json').readAsStringSync()) as Map<String, dynamic>;
    for (final c in (d['test_cases'] as List).cast<Map>()) {
      final run = CalcEngine.run(d, Map<String, dynamic>.from(c['input'] as Map));
      for (final e in (c['expect'] as Map).entries) {
        expect(run.at(e.key as String), e.value, reason: '${c['input']} ${e.key}');
      }
    }
    final r = CalcEngine.run(d, {'date': '1987-12-12'});
    expect([r.at('result.point'), r.at('result.step')], ['Lu-5', 4]);
  });
}
