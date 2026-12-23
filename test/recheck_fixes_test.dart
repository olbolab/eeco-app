import 'helpers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

void main() {
  testWidgets('a missing alumni profile does not talk about news', (t) async {
    final a = FakeAdapter({'GET /me': (200, _user), 'GET /alumni/999': (404, {'code': 'not_found'})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni/999'));
    await t.pumpAndSettle();
    expect(find.text('Цей запис недоступний або видалений'), findsOneWidget);
    expect(find.textContaining('новина'), findsNothing);
  });

  for (final route in ['/study', '/seminars/7']) {
    testWidgets('a failed load on $route explains itself', (t) async {
      final a = FakeAdapter({
        'GET /me': (200, _user),
        'GET /me/study': (500, {'code': 'server'}),
        'GET /seminars/7': (500, {'code': 'server'}),
      });
      await t.pumpWidget(appWith(a, token: 'tok', initial: route));
      await t.pumpAndSettle();
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(seconds: 2));
      }
      expect(find.byKey(const Key('retry-message')), findsOneWidget);
      expect(find.text('Повторити'), findsOneWidget);
    });
  }
}
