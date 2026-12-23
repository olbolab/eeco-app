import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';
import 'seminar_schedule_test.dart' show user, sem;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a cancelled seminar stays in the student list with a label and no actions', (t) async {
    final cancelled = {
      ...sem(7, 'Краніосакральна терапія', DateTime(2099, 1, 20, 10)),
      'status': 'reject',
      'my_registration': 'reject',
      'registration': {'status': 'cancelled', 'payment': 'none', 'attendance': 'none'},
      'cancel': {'allowed': false, 'deadline': null},
    };
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': [cancelled]}),
      'GET /seminars/7': (200, {'data': cancelled}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars'));
    await t.pumpAndSettle();

    expect(find.textContaining('Семінар скасовано'), findsOneWidget);
    expect(find.byKey(const Key('register:7')), findsNothing);
    expect(find.byKey(const Key('cancel:7')), findsNothing);
    expect(find.byKey(const Key('cancel-closed:7')), findsNothing);

    await t.tap(find.byKey(const Key('seminar:7')));
    await t.pumpAndSettle();
    expect(find.textContaining('Семінар скасовано'), findsWidgets);
    expect(find.byKey(const Key('detail-register')), findsNothing);
    expect(find.byKey(const Key('detail-cancel')), findsNothing);
    expect(find.byKey(const Key('detail-cancel-closed')), findsNothing);
  });
}
