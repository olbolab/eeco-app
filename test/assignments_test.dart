import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

const _assignment = {'id': 1, 'seminar_id': 5, 'seminar': 'Тестовий семінар', 'title': 'Опрацювати розділ 3', 'body': null, 'due_on': '2026-12-30', 'done': false, 'done_at': null};

Map<String, (int, Object?)> studentRoutes({List<Object?> items = const [_assignment]}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'С', 'last_name': 'Т', 'phone': '+380670000001', 'roles': ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/study': (200, {'level': 0, 'hours_total': 0, 'hours_counting_from': null, 'items': []}),
      'GET /me/certificates': (200, {'data': []}),
      'GET /me/assignments': (200, {'data': items}),
      'PUT /me/assignments/1/done': (200, {'id': 1, 'done': true}),
    };

Map<String, (int, Object?)> teacherRoutes() => {
      'GET /app/bootstrap': (200, {'teacher': {'participant_tools': true}}), // кнопки завдань вмикає сервер
      'GET /me': (200, {'id': 1, 'first_name': 'Т', 'last_name': 'В', 'phone': '+380670000001', 'roles': ['teacher']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /teacher/seminars': (200, {'data': [{'id': 5, 'title': 'Тестовий семінар', 'starts_at': '2026-12-10T10:00:00+02:00', 'city': 'Київ', 'registered': 2, 'visited': 0, 'can_mark': true}]}),
      'GET /teacher/seminars/5/roster': (200, {'seminar': {'id': 5, 'title': 'Тестовий семінар', 'can_mark': true}, 'data': []}),
      'GET /teacher/seminars/5/assignments': (200, {'data': [{'id': 7, 'seminar_id': 5, 'title': 'Старе завдання', 'body': null, 'due_on': null, 'participants': 4, 'done': 1}]}),
      'POST /teacher/seminars/5/assignments': (201, {'id': 8}),
      'DELETE /teacher/assignments/7': (204, {}),
      'GET /teacher/assignments/7/feedback': (200, {'data': [
        {'user_id': 11, 'name': 'Анна Іванова', 'done': true, 'feedback': null},
        {'user_id': 12, 'name': 'Борис Петренко', 'done': false, 'feedback': 'Доопрацюйте'},
      ]}),
      'PUT /teacher/assignments/7/feedback/11': (200, {'user_id': 11, 'feedback': 'Добре'}),
      'DELETE /teacher/assignments/7/feedback/12': (204, {}),
    };

void main() {
  testWidgets('study screen shows assignments entry; student marks one done', (t) async {
    phone(t);
    final a = FakeAdapter(studentRoutes());
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('study-assignments')));
    await t.pumpAndSettle();
    expect(find.text('Опрацювати розділ 3'), findsOneWidget);
    await t.tap(find.byKey(const Key('assignment:1')));
    await t.pumpAndSettle();
    expect(a.calls, contains('PUT /me/assignments/1/done'));
  });

  testWidgets('study screen hides assignments card when there are none', (t) async {
    phone(t);
    await t.pumpWidget(appWith(FakeAdapter(studentRoutes(items: const [])), token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('study-assignments')), findsNothing);
  });

  testWidgets('teacher creates and deletes an assignment', (t) async {
    phone(t);
    final a = FakeAdapter(teacherRoutes());
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tseminar:5')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('t-assignments')));
    await t.pumpAndSettle();
    expect(find.text('Старе завдання'), findsOneWidget);
    await t.tap(find.byKey(const Key('assignment-add')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('assignment-title')), 'Нове завдання');
    await t.enterText(find.byKey(const Key('assignment-body')), 'Опис');
    await t.tap(find.byKey(const Key('assignment-create')));
    await t.pumpAndSettle();
    expect(a.bodies['POST /teacher/seminars/5/assignments'], {'title': 'Нове завдання', 'body': 'Опис'});
    await t.tap(find.byKey(const Key('tassignment-del:7')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('assignment-delete-confirm')));
    await t.pumpAndSettle();
    expect(a.calls, contains('DELETE /teacher/assignments/7'));
  });

  testWidgets('teacher leaves and removes comments for students', (t) async {
    phone(t);
    final a = FakeAdapter(teacherRoutes());
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tseminar:5')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('t-assignments')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tassignment-fb:7')));
    await t.pumpAndSettle();
    expect(find.text('Анна Іванова'), findsOneWidget);
    expect(find.text('Доопрацюйте'), findsOneWidget);
    await t.tap(find.byKey(const Key('fb-user:11')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('feedback-remove')), findsNothing); // коментаря ще немає
    await t.enterText(find.byKey(const Key('feedback-text')), '  Добре  ');
    await t.tap(find.byKey(const Key('feedback-save')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /teacher/assignments/7/feedback/11'], {'body': 'Добре'});
    await t.tap(find.byKey(const Key('fb-user:12')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('feedback-remove')));
    await t.pumpAndSettle();
    expect(a.calls, contains('DELETE /teacher/assignments/7/feedback/12'));
  });

  testWidgets('student sees the teacher comment under the assignment', (t) async {
    phone(t);
    final a = FakeAdapter(studentRoutes(items: [
      {..._assignment, 'feedback': {'body': 'Добре, доповніть пункт 2', 'at': '2026-12-18T10:00:00+02:00'}},
    ]));
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/assignments'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('assignment-feedback:1')), findsOneWidget);
    expect(find.textContaining('Добре, доповніть пункт 2'), findsOneWidget);
  });
}
