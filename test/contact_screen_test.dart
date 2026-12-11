import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const user = {
  'id': 1,
  'first_name': 'Олена',
  'last_name': 'П',
  'phone': '+380671112233',
  'roles': ['student'],
};

void main() {
  testWidgets('phone change: request code, confirm, shows approval pending', (
    t,
  ) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/contact': (200, {'phone': null, 'email': null}),
      'POST /me/contact/phone': (200, {'status': 'pending_code'}),
      'POST /me/contact/phone/confirm': (200, {'status': 'awaiting_approval'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.person_outline).last);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('contact')));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('contact-phone-code')), findsNothing);
    await t.enterText(find.byKey(const Key('contact-phone')), '+380501234567');
    await t.tap(find.byKey(const Key('contact-phone-go')));
    await t.pumpAndSettle();
    expect(a.calls, contains('POST /me/contact/phone'));
    expect(find.byKey(const Key('contact-phone-code')), findsOneWidget);

    await t.enterText(find.byKey(const Key('contact-phone-code')), '123456');
    await t.tap(find.byKey(const Key('contact-phone-go')));
    await t.pumpAndSettle();
    expect(a.calls, contains('POST /me/contact/phone/confirm'));
    expect(find.byKey(const Key('contact-phone-code')), findsNothing);
  });
}
