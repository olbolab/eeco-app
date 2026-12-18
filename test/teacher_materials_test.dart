import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:eeco_app/core/file_pick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Map<String, (int, Object?)> routes({int status = 201}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'Т', 'last_name': 'В', 'phone': '+380670000001', 'roles': ['teacher']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /teacher/seminars': (200, {'data': []}),
      'GET /teacher/materials': (200, {'data': [{'id': 3, 'title': 'Стара лекція', 'type': 'pdf', 'status': 'review', 'created_at': '2026-12-18T08:00:00+02:00'}]}),
      'POST /teacher/materials': (status, status == 201 ? {'id': 4, 'status': 'review'} : {'code': 'material.limit'}),
    };

void main() {
  testWidgets('teacher uploads a PDF for review and sees statuses', (t) async {
    phone(t);
    final a = FakeAdapter(routes());
    await t.pumpWidget(appWith(a, token: 'tok', extra: [
      filePickProvider.overrideWithValue((_) async => PickedFile('lesson.pdf', Uint8List.fromList([37, 80, 68, 70]))),
    ]));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('t-materials')));
    await t.pumpAndSettle();
    expect(find.text('Стара лекція'), findsOneWidget);
    await t.tap(find.byKey(const Key('material-add')));
    await t.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'lesson'), findsOneWidget); // назва з імені файлу
    await t.enterText(find.byKey(const Key('material-title')), 'Лекція 1');
    await t.tap(find.byKey(const Key('material-send')));
    await t.pumpAndSettle();
    final body = a.bodies['POST /teacher/materials'] as FormData;
    expect(body.fields.single.key, 'title');
    expect(body.fields.single.value, 'Лекція 1');
    expect(body.files.single.key, 'file');
    expect(body.files.single.value.filename, 'lesson.pdf');
  });
}
