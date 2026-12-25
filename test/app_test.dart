import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};
final seminar = {'id': 7, 'title': 'Краніосакральна терапія', 'starts_at': '2027-01-20T10:00:00+02:00', 'city': 'Київ', 'seats_left': 3, 'my_registration': null};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('login by phone and code leads to home', (t) async {
    final a = FakeAdapter({
      'POST /auth/otp/request': (202, {'status': 'sent'}),
      'POST /auth/otp/verify': (200, {'access_token': 'tok', 'expires_at': '2027-01-01T00:00:00Z', 'user': user}),
    });
    await t.pumpWidget(appWith(a));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);

    await t.enterText(find.byKey(const Key('phone')), '+380671112233');
    await t.tap(find.byKey(const Key('submit')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('code')), '000000');
    await t.pump();
    await t.tap(find.byKey(const Key('submit')));
    await t.pumpAndSettle();

    expect(a.calls, containsAll(['POST /auth/otp/request', 'POST /auth/otp/verify']));
    // після входу доступні два напрями: показується вибір
    expect(find.byKey(const Key('direction:osteopathy')), findsOneWidget); // доступні два напрями: показується вибір
    expect(find.byKey(const Key('direction:acupuncture')), findsOneWidget);
    await t.tap(find.byKey(const Key('direction:osteopathy')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
    expect(find.byKey(const Key('tile:/atlas')), findsOneWidget); // атлас і калькулятори є в обох напрямах
  });

  testWidgets('invalid code shows localized error', (t) async {
    final a = FakeAdapter({
      'POST /auth/otp/request': (202, {'status': 'sent'}),
      'POST /auth/otp/verify': (422, {'code': 'auth.invalid_code', 'title': 'Invalid code'}),
    });
    await t.pumpWidget(appWith(a));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('phone')), '+380671112233');
    await t.tap(find.byKey(const Key('submit')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('code')), '1111');
    await t.pumpAndSettle();
    // неповний код на сервер не відправляється: кнопка неактивна, поки не введено всі цифри
    expect(t.widget<FilledButton>(find.byKey(const Key('submit'))).onPressed, isNull);
    await t.enterText(find.byKey(const Key('code')), '111111');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('submit')));
    await t.pumpAndSettle();
    expect(find.text('Невірний або прострочений код'), findsOneWidget);
  });

  testWidgets('stored token restores session; seminars list and register', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': [seminar]}),
      'POST /seminars/7/registration': (201, {...seminar, 'my_registration': 'wait'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/seminars')));
    await t.pumpAndSettle();
    expect(find.text('Краніосакральна терапія'), findsOneWidget);

    a.routes['GET /seminars'] = (200, {'data': [{...seminar, 'my_registration': 'wait'}]});
    await t.tap(find.byKey(const Key('register:7')));
    await t.pumpAndSettle();
    expect(a.calls, contains('POST /seminars/7/registration'));
    expect(find.byKey(const Key('cancel:7')), findsOneWidget);
  });

  testWidgets('401 on restore sends user to login', (t) async {
    final a = FakeAdapter({'GET /me': (401, {'code': 'auth.unauthenticated'})});
    await t.pumpWidget(appWith(a, token: 'old'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });
}
