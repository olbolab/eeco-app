import 'package:eeco_app/features/library/library_screen.dart' show pdfViewBuilderProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Map<String, (int, Object?)> base({bool teacher = true, bool canMark = true, List<Object?> certs = const []}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'Т', 'last_name': 'В', 'phone': '+380670000001', 'roles': teacher ? ['teacher'] : ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /teacher/seminars': (200, {'data': [{'id': 5, 'title': 'Тестовий семінар', 'starts_at': '2026-12-10T10:00:00+02:00', 'city': 'Київ', 'registered': 2, 'visited': 0, 'can_mark': canMark}]}),
      'GET /teacher/seminars/5/roster': (200, {
        'seminar': {'id': 5, 'title': 'Тестовий семінар', 'can_mark': canMark},
        'data': [
          {'user_id': 11, 'name': 'Олена Петренко', 'phone_tail': '0001', 'status': 'wait', 'certificate': null},
          {'user_id': 12, 'name': 'Іван Мельник', 'phone_tail': '0002', 'status': 'visited', 'certificate': 'issued'},
        ],
      }),
      'PUT /teacher/seminars/5/attendance': (200, {'status': 'visited', 'certificate': 'issued'}),
      'GET /me/study': (200, {'level': 0, 'hours_total': 0, 'hours_counting_from': null, 'items': []}),
      'GET /me/certificates': (200, {'data': certs}),
      'GET /me/certificates/3/pdf': (200, {}),
    };

Map<String, (int, Object?)> multiDay() => {
      ...base(),
      'GET /teacher/seminars/5/roster': (200, {
        'seminar': {'id': 5, 'title': 'Тестовий семінар', 'can_mark': true, 'days': ['2026-12-09', '2026-12-10', '2026-12-11'], 'today': '2026-12-10'},
        'data': [
          {'user_id': 11, 'name': 'Олена Петренко', 'phone_tail': '0001', 'status': 'wait', 'certificate': null, 'days': [{'date': '2026-12-09', 'present': true}]},
        ],
      }),
      'PUT /teacher/seminars/5/attendance-day': (200, {'status': 'wait', 'certificate': null}),
    };

Map<String, (int, Object?)> withExam() => {
      ...base(),
      'GET /teacher/seminars/5/roster': (200, {
        'seminar': {'id': 5, 'title': 'Тестовий семінар', 'can_mark': true},
        'exams': [{'id': 9, 'kind': 'exam', 'name': 'Іспит з анатомії'}],
        'data': [
          {'user_id': 11, 'name': 'Олена Петренко', 'phone_tail': '0001', 'status': 'visited', 'certificate': null, 'exam_results': {}},
        ],
      }),
      'PUT /teacher/seminars/5/exams/9/result': (200, {'status': 'passed', 'score': null}),
    };

void main() {
  testWidgets('teacher enters an exam result for a student', (t) async {
    phone(t);
    final a = FakeAdapter(withExam());
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tseminar:5')));
    await t.pumpAndSettle();
    expect(find.text('Іспит з анатомії'), findsOneWidget);
    await t.tap(find.descendant(of: find.byKey(const Key('exam:11:9')), matching: find.text('Складено')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /teacher/seminars/5/exams/9/result'], {'user_id': 11, 'status': 'passed'});
  });


  testWidgets('multi-day seminar: day chips cycle the mark, future days are locked', (t) async {
    phone(t);
    final a = FakeAdapter(multiDay());
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tseminar:5')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('day:11:2026-12-10')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /teacher/seminars/5/attendance-day'], {'user_id': 11, 'day': '2026-12-10', 'present': true});
    await t.tap(find.byKey(const Key('day:11:2026-12-09')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /teacher/seminars/5/attendance-day'], {'user_id': 11, 'day': '2026-12-09', 'present': false});
    final future = t.widget<ActionChip>(find.byKey(const Key('day:11:2026-12-11')));
    expect(future.onPressed, isNull);
  });

  testWidgets('teacher sends an announcement to seminar participants', (t) async {
    phone(t);
    final a = FakeAdapter({...base(), 'GET /app/bootstrap': (200, {'teacher': {'participant_tools': true}}), 'POST /teacher/seminars/5/announcements': (201, {'recipients': 2, 'delivered': 2})});
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tseminar:5')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('t-announce')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('announce-lang:uk')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('announce-title:uk')), 'Зміна аудиторії');
    await t.enterText(find.byKey(const Key('announce-body:uk')), 'Зустрічаємось у залі 2');
    await t.tap(find.byKey(const Key('announce-lang:pl')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('announce-title:pl')), 'Zmiana sali');
    await t.enterText(find.byKey(const Key('announce-body:pl')), 'Spotykamy się w sali 2');
    await t.tap(find.byKey(const Key('announce-lang:en'))); // англійська лишається порожньою і не йде в запит
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('announce-title:en')), 'Only title');
    await t.tap(find.byKey(const Key('announce-send')));
    await t.pumpAndSettle();
    expect(a.bodies['POST /teacher/seminars/5/announcements'], {
      'title': {'uk': 'Зміна аудиторії', 'pl': 'Zmiana sali'},
      'body': {'uk': 'Зустрічаємось у залі 2', 'pl': 'Spotykamy się w sali 2'},
    });
  });

  testWidgets('teacher tile only for teachers', (t) async {
    phone(t);
    await t.pumpWidget(appWith(FakeAdapter(base(teacher: false)), token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/teacher')), findsNothing);
  });

  testWidgets('teacher marks a student as attended; locked state disables marking', (t) async {
    phone(t);
    final a = FakeAdapter(base());
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tseminar:5')));
    await t.pumpAndSettle();
    expect(find.text('Олена Петренко'), findsOneWidget);
    expect(find.textContaining('…0001'), findsOneWidget);
    // отмечаем «посетил» у первой студентки
    await t.tap(find.descendant(of: find.byKey(const Key('student:11')), matching: find.byIcon(Icons.check)));
    await t.pumpAndSettle();
    expect(a.calls, contains('PUT /teacher/seminars/5/attendance'));
    expect(a.bodies['PUT /teacher/seminars/5/attendance'], {'user_id': 11, 'status': 'visited'});
  });

  testWidgets('roster is read-only when the server says marking is not open', (t) async {
    phone(t);
    final a = FakeAdapter(base(canMark: false));
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tseminar:5')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('mark-locked')), findsOneWidget);
    await t.tap(find.descendant(of: find.byKey(const Key('student:11')), matching: find.byIcon(Icons.check)), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(a.calls, isNot(contains('PUT /teacher/seminars/5/attendance')));
  });

  testWidgets('student sees issued certificates in My study and opens the PDF through the viewer', (t) async {
    phone(t);
    final a = FakeAdapter(base(teacher: false, certs: [
      {'id': 3, 'number': 'C-3', 'title': 'Тестовий семінар', 'hours': 24, 'date': '2026-12-10', 'verify_code': 'ABC', 'verify_url': 'http://x/v/ABC'}
    ]));
    a.raw['GET /me/certificates/3/pdf'] = [37, 80, 68, 70]; // «%PDF»
    await t.pumpWidget(appWith(a, token: 'tok', extra: [pdfViewBuilderProvider.overrideWithValue((bytes, name) => Text('pdf:${bytes.length}:$name'))]));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/study')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cert:3')), findsOneWidget);
    await t.tap(find.byKey(const Key('cert:3')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /me/certificates/3/pdf'));
    expect(find.text('pdf:4:certificate-3.pdf'), findsOneWidget);
  });

  testWidgets('teacher opens presentation base and teaching hours', (t) async {
    phone(t);
    final a = FakeAdapter({
      ...base(),
      'GET /library/materials?category=teacher_presentations': (200, {'data': [{'id': 7, 'title': 'Вигадана презентація', 'type': 'pdf', 'locked': false}]}),
      'GET /teacher/hours': (200, {'total': 14.5, 'by_year': {'2026': 14.5}, 'items': [{'seminar_id': 5, 'title': 'Тестовий семінар', 'city': 'Київ', 'date': '2026-12-10', 'hours': 12, 'source': 'auto', 'note': null}]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('t-presentations')));
    await t.pumpAndSettle();
    expect(find.text('Вигадана презентація'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('t-hours')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /teacher/hours'));
    expect(find.byKey(const Key('hours-total')), findsOneWidget);
    expect(find.text('Тестовий семінар'), findsOneWidget);
  });
}
