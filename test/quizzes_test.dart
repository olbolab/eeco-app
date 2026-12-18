import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

const _quiz = {
  'id': 3, 'name': 'Демо-тест', 'kind': 'practice', 'time_limit_seconds': null, 'max_attempts': 2, 'pass_percent': 60.0,
  'attempts_used': 0, 'best_percent': null, 'passed': false, 'active_attempt_id': null, 'available_from': null, 'available_until': null, 'open': true,
};

const _attempt = {
  'id': 9, 'quiz_id': 3, 'status': 'active', 'started_at': '2026-12-18T10:00:00+02:00', 'deadline_at': null, 'remaining_seconds': null,
  'questions': [
    {'id': 11, 'type': 'single', 'text': '2+2?', 'options': [{'id': 'o1', 'text': '3'}, {'id': 'o2', 'text': '4'}], 'points': 2.0, 'response': null},
    {'id': 12, 'type': 'truefalse', 'text': 'Земля кругла', 'options': null, 'points': 1.0, 'response': null},
  ],
};

Map<String, (int, Object?)> routes({List<Object?> quizzes = const [_quiz]}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'С', 'last_name': 'Т', 'phone': '+380670000001', 'roles': ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/study': (200, {'level': 0, 'hours_total': 0, 'hours_counting_from': null, 'items': []}),
      'GET /me/certificates': (200, {'data': []}),
      'GET /me/assignments': (200, {'data': []}),
      'GET /me/quizzes': (200, {'data': quizzes}),
      'POST /quizzes/3/attempts': (201, _attempt),
      'PUT /quiz-attempts/9/answers/11': (200, {'saved': true}),
      'PUT /quiz-attempts/9/answers/12': (200, {'saved': true}),
      'POST /quiz-attempts/9/finish': (200, {
        'id': 9, 'quiz_id': 3, 'status': 'finished', 'score': 2.0, 'max_score': 3.0, 'percent': 66.67, 'passed': true, 'finished_at': '2026-12-18T10:05:00+02:00',
        'review': [
          {'id': 11, 'type': 'single', 'text': '2+2?', 'options': [{'id': 'o1', 'text': '3'}, {'id': 'o2', 'text': '4'}], 'response': 'o2', 'correct': 'o2', 'score': 2.0, 'points': 2.0, 'explanation': 'Бо чотири'},
          {'id': 12, 'type': 'truefalse', 'text': 'Земля кругла', 'options': null, 'response': false, 'correct': true, 'score': 0.0, 'points': 1.0, 'explanation': null},
        ],
      }),
    };

void main() {
  testWidgets('student opens a test from the study screen, answers, finishes and sees the review', (t) async {
    phone(t);
    final a = FakeAdapter(routes());
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('study-quizzes')));
    await t.pumpAndSettle();
    expect(find.text('Демо-тест'), findsOneWidget);

    await t.tap(find.byKey(const Key('quiz:3')));
    await t.pumpAndSettle();
    expect(a.calls, contains('POST /quizzes/3/attempts'));
    expect(find.textContaining('2+2?'), findsOneWidget);

    await t.tap(find.byKey(const Key('q11:o2')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('q12:false')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /quiz-attempts/9/answers/11'], {'response': 'o2'});
    expect(a.bodies['PUT /quiz-attempts/9/answers/12'], {'response': false});

    await t.ensureVisible(find.byKey(const Key('quiz-finish')));
    await t.tap(find.byKey(const Key('quiz-finish')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('quiz-finish-confirm')));
    await t.pumpAndSettle();
    expect(a.calls, contains('POST /quiz-attempts/9/finish'));
    expect(find.byKey(const Key('quiz-verdict')), findsOneWidget);
    expect(find.textContaining('2/3'), findsOneWidget);
    expect(find.text('Бо чотири'), findsOneWidget);
  });

  testWidgets('study screen hides the tests card when the module is off (empty list)', (t) async {
    phone(t);
    await t.pumpWidget(appWith(FakeAdapter(routes(quizzes: const [])), token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('study-quizzes')), findsNothing);
  });

  testWidgets('a closed test has no start button', (t) async {
    phone(t);
    final closed = {..._quiz, 'open': false, 'attempts_used': 2};
    await t.pumpWidget(appWith(FakeAdapter(routes(quizzes: [closed])), token: 'tok', initial: '/quizzes'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('quiz:3')), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('start failure shows a message', (t) async {
    phone(t);
    final r = routes()..['POST /quizzes/3/attempts'] = (409, {'code': 'quiz.no_attempts_left'});
    await t.pumpWidget(appWith(FakeAdapter(r), token: 'tok', initial: '/quizzes/3/run'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('quiz-start-failed')), findsOneWidget);
  });
}
