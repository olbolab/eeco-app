import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

const _user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('no channel switch when e-mail login is off on the server', (t) async {
    final a = FakeAdapter({'GET /app/bootstrap': (200, {'auth': {'code_length': 6, 'email_login': false}})});
    await t.pumpWidget(appWith(a));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('switch-channel')), findsNothing);
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });

  testWidgets('login by e-mail code leads to the app', (t) async {
    final a = FakeAdapter({
      'GET /app/bootstrap': (200, {'auth': {'code_length': 6, 'email_login': true}}),
      'POST /auth/email/request': (202, {'status': 'sent'}),
      'POST /auth/email/verify': (200, {'access_token': 'tok', 'expires_at': '2027-01-01T00:00:00Z', 'user': _user}),
    });
    await t.pumpWidget(appWith(a));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('switch-channel')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsNothing);
    await t.enterText(find.byKey(const Key('email')), 'olena@example.com');
    await t.tap(find.byKey(const Key('submit')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('switch-channel')), findsNothing); // після відправки коду канал не міняємо
    await t.enterText(find.byKey(const Key('code')), '000000');
    await t.pump();
    await t.tap(find.byKey(const Key('submit')));
    await t.pumpAndSettle();
    expect(a.calls, containsAll(['POST /auth/email/request', 'POST /auth/email/verify']));
    expect(a.calls, isNot(contains('POST /auth/otp/request')));
    expect(a.bodies['POST /auth/email/request'], {'email': 'olena@example.com'});
    expect(find.byKey(const Key('direction:osteopathy')), findsOneWidget); // доступні два напрями: показується вибір
    expect(find.byKey(const Key('direction:acupuncture')), findsOneWidget);
    await t.tap(find.byKey(const Key('direction:osteopathy')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
  });

  testWidgets('can switch back to phone login', (t) async {
    final a = FakeAdapter({'GET /app/bootstrap': (200, {'auth': {'code_length': 6, 'email_login': true}})});
    await t.pumpWidget(appWith(a));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('switch-channel')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('switch-channel')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });
}
