import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_test.dart' show user;
import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('first launch: three intro screens, then login; shown only once', (t) async {
    await t.pumpWidget(appWith(FakeAdapter({}), initial: '/splash'));
    await t.pump();
    await t.tap(find.byKey(const Key('splash')));
    await t.pumpAndSettle();
    expect(find.text('Розклад і реєстрація'), findsOneWidget);

    await t.tap(find.byKey(const Key('onb-next')));
    await t.pumpAndSettle();
    expect(find.text('Бібліотека і моє навчання'), findsOneWidget);
    await t.tap(find.byKey(const Key('onb-next')));
    await t.pumpAndSettle();
    expect(find.text('Атлас і калькулятори'), findsOneWidget);
    expect(find.text('Розпочати'), findsOneWidget);
    await t.tap(find.byKey(const Key('onb-next')));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('phone')), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getBool('onboarding_done'), isTrue);
  });

  testWidgets('skip goes straight to login and is remembered', (t) async {
    await t.pumpWidget(appWith(FakeAdapter({}), initial: '/splash'));
    await t.pump();
    await t.tap(find.byKey(const Key('splash')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('onb-skip')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getBool('onboarding_done'), isTrue);
  });

  testWidgets('a signed-in user never sees the intro', (t) async {
    final a = FakeAdapter({'GET /me': (200, user), 'GET /notifications/unread-count': (200, {'count': 0})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/splash'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('splash')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('onb-next')), findsNothing);
    expect(find.byKey(const Key('direction:osteopathy')), findsOneWidget); // вибір напряму
    await t.tap(find.byKey(const Key('direction:osteopathy')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
  });
}
