import 'package:eeco_app/features/seminars/seminars.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';
import 'seminar_schedule_test.dart' show user, sem;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('contact: phone is required, call link keeps only digits and plus, older servers give null', () {
    expect(BranchContact.fromJson(null), isNull);
    expect(BranchContact.fromJson({'name': 'Тест', 'phone': ' '}), isNull);
    final c = BranchContact.fromJson({'name': ' Тест Філія ', 'phone': '+359 (00) 000-000'})!;
    expect(c.name, 'Тест Філія');
    expect(c.callUri.toString(), 'tel:+35900000000');
  });

  testWidgets('seminar page shows the local contact and a tap on the phone dials it', (t) async {
    final opened = <Uri>[];
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars/7': (200, {
        'data': {
          ...sem(7, 'Семінар', DateTime(2099, 1, 20, 10)),
          'contact': {'name': 'Тест Філія', 'phone': '+359 00 000 000'},
        },
      }),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars/7', extra: [
      urlOpenerProvider.overrideWithValue((u) async {
        opened.add(u);
        return true;
      }),
    ]));
    await t.pumpAndSettle();

    expect(find.text('Контакт на місці: Тест Філія'), findsOneWidget);
    await t.tap(find.descendant(of: find.byKey(const Key('seminar-contact-call')), matching: find.byType(TextButton)));
    await t.pumpAndSettle();
    expect(opened.single.toString(), 'tel:+35900000000');
  });

  testWidgets('seminar without a contact shows no contact row', (t) async {
    final a = FakeAdapter({'GET /me': (200, user), 'GET /seminars/7': (200, {'data': sem(7, 'Семінар', DateTime(2099, 1, 20, 10))})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars/7'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('seminar-contact')), findsNothing);
  });

  testWidgets('«Контакти філій» lists the cities from the server and dials on tap', (t) async {
    final opened = <Uri>[];
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /branch-contacts': (200, {
        'data': [
          {'id': 1, 'city': 'Варна', 'country': 'Болгарія', 'name': 'Тест Філія', 'phone': '+359 00 000 000'},
        ],
      }),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/about/branch-contacts', extra: [
      urlOpenerProvider.overrideWithValue((u) async {
        opened.add(u);
        return true;
      }),
    ]));
    await t.pumpAndSettle();

    expect(find.text('Варна, Болгарія'), findsOneWidget);
    expect(find.text('Тест Філія'), findsOneWidget);
    await t.tap(find.text('+359 00 000 000'));
    await t.pumpAndSettle();
    expect(opened.single.toString(), 'tel:+35900000000');
  });

  testWidgets('empty list says so', (t) async {
    final a = FakeAdapter({'GET /me': (200, user), 'GET /branch-contacts': (200, {'data': []})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/about/branch-contacts'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('branch-contacts-empty')), findsOneWidget);
  });
}
