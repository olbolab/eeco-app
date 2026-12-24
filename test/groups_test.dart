import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Map<String, (int, Object?)> routes() => {
      'GET /me': (200, {'id': 1, 'first_name': 'Т', 'last_name': 'В', 'phone': '+380670000001', 'roles': ['teacher']}),
      'GET /app/bootstrap': (200, {'modules': {'groups': true}}), // модуль груп типово вимкнений (відповідь директора 24.12.2026)
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /teacher/seminars': (200, {'data': []}),
      'GET /teacher/groups': (200, {'data': [{'id': 7, 'code': 'OST-1', 'name': 'Група 1', 'title': 'Група 1', 'region': 'Львів', 'level': 2, 'members': 2}]}),
      'GET /teacher/groups/7': (200, {'id': 7, 'title': 'Група 1', 'region': 'Львів', 'level': 2, 'members': [{'id': 11, 'name': 'Олена Петренко', 'has_photo': false}, {'id': 12, 'name': 'Іван Мельник', 'has_photo': false}]}),
      'POST /teacher/groups/7/announcements': (201, {'recipients': 2, 'delivered': 2}),
      'GET /me/groups': (200, {'data': [{'id': 7, 'code': 'OST-1', 'title': 'Група 1', 'region': 'Львів', 'level': 2, 'curators': [{'id': 5, 'name': 'Марія Куратор'}], 'seminars': [{'id': 3, 'title': 'Обов\'язковий семінар', 'starts_at': '2026-12-30T10:00:00+02:00'}]}]}),
    };

void main() {
  testWidgets('teacher opens own group, sees students and sends an announcement', (t) async {
    phone(t);
    final a = FakeAdapter(routes());
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('t-groups')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tgroup:7')));
    await t.pumpAndSettle();
    expect(find.text('Олена Петренко'), findsOneWidget);
    expect(find.text('Іван Мельник'), findsOneWidget);
    await t.tap(find.byKey(const Key('group-announce')));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).at(0), 'Заняття');
    await t.enterText(find.byType(TextField).at(1), 'Починаємо о 10:00');
    await t.tap(find.byKey(const Key('announce-send')));
    await t.pumpAndSettle();
    expect(a.calls, contains('POST /teacher/groups/7/announcements'));
  });

  testWidgets('student sees own group with curators and required seminars', (t) async {
    phone(t);
    final a = FakeAdapter(routes());
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/groups'));
    await t.pumpAndSettle();
    expect(find.text('Група 1'), findsOneWidget);
    expect(find.text('Марія Куратор'), findsOneWidget);
    expect(find.byKey(const Key('group-seminar:3')), findsOneWidget);
  });
}
