import 'package:eeco_app/features/seminars/seminars.dart' show urlOpenerProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Map<String, (int, Object?)> routes({bool coursesOn = true, bool locked = false}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'С', 'last_name': 'Т', 'phone': '+380670000001', 'roles': ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /app/bootstrap': (200, {'modules': {'courses': coursesOn}, 'home': {'tiles': [{'id': 'courses', 'visible': true}], 'blocks': []}}),
      'GET /courses?lang=uk': (200, {
        'data': [
          {'id': 1, 'title': 'Вступ до остеопатії', 'description': 'Опис', 'locked': false, 'lessons': 2, 'progress': {'total': 2, 'done': 1, 'percent': 50, 'completed': false}},
          if (locked) {'id': 2, 'title': 'Закритий курс', 'description': null, 'locked': true, 'lock_reason': 'course.role_required', 'lessons': 1, 'progress': null},
        ]
      }),
      'GET /courses/1?lang=uk': (200, {
        'id': 1, 'title': 'Вступ до остеопатії', 'description': 'Опис', 'resume_lesson_id': 11, 'hours_credit': null,
        'progress': {'total': 2, 'done': 1, 'percent': 50, 'completed': false},
        'modules': [
          {'id': 1, 'title': 'Основи', 'lessons': [
            {'id': 10, 'type': 'text', 'title': 'Що таке курс', 'duration_min': 2, 'required': true, 'done': true},
            {'id': 11, 'type': 'video', 'title': 'Відео-урок', 'duration_min': 5, 'required': true, 'done': false},
          ]},
        ],
      }),
      'GET /courses/1/lessons/11?lang=uk': (200, {'id': 11, 'course_id': 1, 'type': 'video', 'title': 'Відео-урок', 'body': 'Текст уроку', 'video': {'source': 'link', 'url': 'https://youtu.be/abc', 'provider': 'youtube'}, 'material': null, 'done': false, 'position_sec': 0}),
      'PUT /courses/1/lessons/11/progress': (200, {'lesson_id': 11, 'progress': {'total': 2, 'done': 2, 'percent': 100, 'completed': true}}),
    };

void main() {
  testWidgets('home shows the courses tile only when the module is on', (t) async {
    phone(t);
    await t.pumpWidget(appWith(FakeAdapter(routes()), token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/courses')), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(appWith(FakeAdapter(routes(coursesOn: false)), token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/courses')), findsNothing);
  });

  testWidgets('old server without courses flag does not show the tile', (t) async {
    phone(t);
    final r = routes()..['GET /app/bootstrap'] = (200, {'modules': {'schedule': true}, 'home': {'tiles': [], 'blocks': []}});
    await t.pumpWidget(appWith(FakeAdapter(r), token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/courses')), findsNothing);
  });

  testWidgets('list shows progress and a locked course with a reason', (t) async {
    phone(t);
    await t.pumpWidget(appWith(FakeAdapter(routes(locked: true)), token: 'tok', initial: '/courses'));
    await t.pumpAndSettle();
    expect(find.text('Вступ до остеопатії'), findsOneWidget);
    expect(find.text('Закритий курс'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('student opens a course, opens the video link and marks the lesson done', (t) async {
    phone(t);
    final opened = <Uri>[];
    final a = FakeAdapter(routes());
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/courses', extra: [urlOpenerProvider.overrideWithValue((u) async { opened.add(u); return true; })]));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('course:1')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('lesson:10')), findsOneWidget);
    await t.tap(find.byKey(const Key('course-continue')));
    await t.pumpAndSettle();
    expect(find.text('Текст уроку'), findsOneWidget);
    await t.tap(find.byKey(const Key('lesson-open-video')));
    await t.pumpAndSettle();
    expect(opened.single.toString(), 'https://youtu.be/abc');
    await t.tap(find.byKey(const Key('lesson-complete')));
    await t.pumpAndSettle();
    expect(a.calls, contains('PUT /courses/1/lessons/11/progress'));
    expect(a.bodies['PUT /courses/1/lessons/11/progress'], {'completed': true});
    expect(find.byKey(const Key('lesson-undo')), findsOneWidget);
  });

  testWidgets('forbidden course shows the reason', (t) async {
    phone(t);
    final r = routes()..['GET /courses/1?lang=uk'] = (403, {'code': 'course.level_required'});
    await t.pumpWidget(appWith(FakeAdapter(r), token: 'tok', initial: '/courses/1'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('course-locked')), findsOneWidget);
  });
}
