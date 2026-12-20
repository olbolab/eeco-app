import 'package:eeco_app/features/seminars/seminars.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';
import 'seminar_schedule_test.dart' show user, sem;

Map<String, Object?> page(Map<String, Object?> extra) => {
      'data': {...sem(7, 'Краніосакральна терапія', DateTime(2099, 1, 20, 10)), ...extra},
    };

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('registration rules are read from the API and default to open registration', () {
    final plain = Seminar.fromJson({'id': 1, 'title': 'A'});
    expect(plain.eligible, isTrue);
    expect(plain.minLevel, isNull);
    expect(plain.joinsWaitlist, isFalse);
    final s = Seminar.fromJson({
      'id': 2,
      'title': 'B',
      'registration_mode': 'waitlist',
      'min_level': 2,
      'eligible': false,
      'registration': {'status': 'pending'},
    });
    expect(s.joinsWaitlist, isTrue);
    expect(s.minLevel, 2);
    expect(s.eligible, isFalse);
    expect(s.pending, isTrue);
  });

  testWidgets('a student below the required level sees the requirement instead of the register button', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars/7': (200, page({'min_level': 2, 'eligible': false})),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars/7'));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('detail-register')), findsNothing);
    expect(find.byKey(const Key('detail-level-required')), findsOneWidget);
    expect(find.text('Потрібен рівень 2'), findsOneWidget);
  });

  testWidgets('a seminar with coordinator confirmation offers a request instead of an instant sign-up', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars/7': (200, page({'registration_mode': 'approval'})),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars/7'));
    await t.pumpAndSettle();
    expect(find.text('Подати заявку'), findsOneWidget);
  });

  testWidgets('a pending registration shows that the coordinator has not confirmed yet', (t) async {
    final b = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars/7': (200, page({'registration_mode': 'approval', 'my_registration': 'wait', 'registration': {'status': 'pending', 'payment': 'none', 'attendance': 'none'}})),
    });
    await t.pumpWidget(appWith(b, token: 'tok', initial: '/seminars/7'));
    await t.pumpAndSettle();
    expect(find.textContaining('Очікує підтвердження координатора'), findsOneWidget);
  });
}
