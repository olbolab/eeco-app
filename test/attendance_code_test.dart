import 'package:eeco_app/core/qr.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Map<String, (int, Object?)> base(String role, {Map<String, (int, Object?)> extra = const {}}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'А', 'last_name': 'Б', 'phone': '+380670000001', 'roles': [role]}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /teacher/seminars': (200, {'data': [{'id': 5, 'title': 'Тестовий семінар', 'starts_at': '2026-12-18T10:00:00+02:00', 'city': 'Київ', 'registered': 2, 'visited': 0, 'can_mark': true}]}),
      'GET /teacher/seminars/5/roster': (200, {'seminar': {'id': 5, 'title': 'Тестовий семінар', 'can_mark': true}, 'data': []}),
      'GET /me/study': (200, {'level': 0, 'hours_total': 0, 'hours_counting_from': null, 'items': []}),
      'GET /me/certificates': (200, {'data': []}),
      'GET /me/assignments': (200, {'data': []}),
      ...extra,
    };

void main() {
  testWidgets('assistant sees the rotating attendance code (teacher no longer marks attendance)', (t) async {
    phone(t);
    final soon = DateTime.now().add(const Duration(seconds: 40)).toUtc().toIso8601String();
    final a = FakeAdapter(base('assistant', extra: {'POST /teacher/seminars/5/attendance-code': (200, {'code': '123456', 'day': '2026-12-18', 'expires_at': soon, 'valid_seconds': 60})}));
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tseminar:5')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('t-code')));
    await t.pumpAndSettle();
    expect(find.text('123 456'), findsOneWidget);
    expect(t.widget<QrView>(find.byKey(const Key('attendance-qr'))).data, 'eeco-attendance:123456');
    await t.pumpWidget(const SizedBox()); // закрыть экран: таймер отсчёта должен остановиться
  });

  testWidgets('teacher sees a hint when the seminar is not today', (t) async {
    phone(t);
    final a = FakeAdapter(base('assistant', extra: {'POST /teacher/seminars/5/attendance-code': (422, {'code': 'attendance.code_not_today'})}));
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/teacher')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tseminar:5')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('t-code')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('attendance-code-not-today')), findsOneWidget);
  });

  testWidgets('student enters the code on the study screen', (t) async {
    phone(t);
    final a = FakeAdapter(base('student', extra: {'POST /me/attendance/code': (200, {'seminar_id': 5, 'title': 'Тестовий семінар', 'day': '2026-12-18'})}));
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('study-checkin')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('checkin-code')), '123456');
    await t.tap(find.byKey(const Key('checkin-send')));
    await t.pumpAndSettle();
    expect(a.bodies['POST /me/attendance/code'], {'code': '123456'});
  });

  testWidgets('student scans the teacher QR code; a foreign QR is refused', (t) async {
    phone(t);
    var raw = 'https://example.org';
    final a = FakeAdapter(base('student', extra: {'POST /me/attendance/code': (200, {'seminar_id': 5, 'title': 'Тестовий семінар', 'day': '2026-12-18'})}));
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/study', extra: [qrScanProvider.overrideWithValue((_) async => raw)]));
    await t.pumpAndSettle();
    Future<void> scan() async {
      await t.tap(find.byKey(const Key('study-checkin')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('checkin-scan')));
      await t.pumpAndSettle();
    }

    await scan();
    expect(a.bodies['POST /me/attendance/code'], isNull);
    raw = attendanceQrData('654321');
    await scan();
    expect(a.bodies['POST /me/attendance/code'], {'code': '654321'});
  });
}
