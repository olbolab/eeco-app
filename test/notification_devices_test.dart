import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

List<Map<String, Object?>> cats({bool reminder = true}) => [
      {'category': 'reminder', 'enabled': reminder, 'required': false},
      {'category': 'announcement', 'enabled': true, 'required': false},
      {'category': 'schedule_change', 'enabled': true, 'required': true},
    ];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('notification categories: optional ones toggle and are saved, required ones are locked', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /me/notification-settings': (200, {'data': cats()}),
      'PUT /me/notification-settings': (200, {'data': cats(reminder: false)}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/settings/notifications'));
    await t.pumpAndSettle();

    expect(tester(t, 'notif:reminder').value, isTrue);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget); // обов'язкова категорія
    expect(find.descendant(of: find.byKey(const Key('notif:schedule_change')), matching: find.byType(Switch)), findsNothing);

    a.routes['GET /me/notification-settings'] = (200, {'data': cats(reminder: false)});
    await t.tap(find.byKey(const Key('notif:reminder')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /me/notification-settings'], {'prefs': {'reminder': false}});
    expect(tester(t, 'notif:reminder').value, isFalse);
  });

  testWidgets('reminder times are chosen separately and hide when reminders are off', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /me/notification-settings': (200, {'data': cats(), 'reminders': {'7d': true, '1d': true}}),
      'PUT /me/notification-settings': (200, {'data': cats()}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/settings/notifications'));
    await t.pumpAndSettle();
    expect(tester(t, 'notif:reminder_7d').value, isTrue);
    a.routes['GET /me/notification-settings'] = (200, {'data': cats(), 'reminders': {'7d': false, '1d': true}});
    await t.tap(find.byKey(const Key('notif:reminder_7d')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /me/notification-settings'], {'prefs': {'reminder_7d': false}});
    expect(tester(t, 'notif:reminder_7d').value, isFalse);
    expect(tester(t, 'notif:reminder_1d').value, isTrue);

    a.routes['GET /me/notification-settings'] = (200, {'data': cats(reminder: false), 'reminders': {'7d': false, '1d': true}});
    await t.tap(find.byKey(const Key('notif:reminder')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('notif:reminder_1d')), findsNothing);
  });

  testWidgets('a failed save puts the switch back', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /me/notification-settings': (200, {'data': cats()}),
      'PUT /me/notification-settings': (500, {'code': 'server'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/settings/notifications'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('notif:reminder')));
    await t.pumpAndSettle();
    expect(tester(t, 'notif:reminder').value, isTrue);
  });

  testWidgets('devices: current one has no end button, another can be signed out after confirmation', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /me/devices': (200, {'data': [
        {'id': 3, 'platform': 'android', 'push': true, 'signed_in_at': '2027-01-01T10:00:00+02:00', 'last_used_at': '2027-01-02T10:00:00+02:00', 'current': true},
        {'id': 2, 'platform': 'ios', 'push': false, 'signed_in_at': '2027-01-01T09:00:00+02:00', 'last_used_at': null, 'current': false},
      ]}),
      'DELETE /me/devices/2': (204, null),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/devices'));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('end-device:3')), findsNothing);
    expect(find.byKey(const Key('end-device:2')), findsOneWidget);

    a.routes['GET /me/devices'] = (200, {'data': [
      {'id': 3, 'platform': 'android', 'push': true, 'signed_in_at': '2027-01-01T10:00:00+02:00', 'last_used_at': '2027-01-02T10:00:00+02:00', 'current': true},
    ]});
    await t.tap(find.byKey(const Key('end-device:2')));
    await t.pumpAndSettle();
    expect(a.calls, isNot(contains('DELETE /me/devices/2'))); // спершу підтвердження
    await t.tap(find.byKey(const Key('confirm-end-device')));
    await t.pumpAndSettle();
    expect(a.calls, contains('DELETE /me/devices/2'));
    expect(find.byKey(const Key('device:2')), findsNothing);
  });

  testWidgets('profile screen links to both screens', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /me/devices': (200, {'data': <Object>[]}),
      'GET /me/notification-settings': (200, {'data': cats()}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/profile'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byKey(const Key('devices')), 100);
    await t.tap(find.byKey(const Key('devices')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /me/devices'));
  });
}

SwitchListTile tester(WidgetTester t, String key) => t.widget<SwitchListTile>(find.byKey(Key(key)));
