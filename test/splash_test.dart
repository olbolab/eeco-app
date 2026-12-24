import 'package:eeco_app/core/directions.dart';
import 'package:eeco_app/features/splash/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_test.dart' show user;
import 'helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    hiddenDirections = {}; // тут перевіряється вибір напряму, а не приховування (див. director_answers_test)
  });

  testWidgets('splash: tap leads to login when signed out and intro already seen', (t) async {
    SharedPreferences.setMockInitialValues({'onboarding_done': true});
    await t.pumpWidget(appWith(FakeAdapter({}), initial: '/splash'));
    await t.pump();
    expect(find.byType(SplashScreen), findsOneWidget);
    await t.tap(find.byKey(const Key('splash')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });

  testWidgets('splash: signed in without direction goes to the choice; acupuncture home has atlas', (t) async {
    final a = FakeAdapter({'GET /me': (200, user), 'GET /notifications/unread-count': (200, {'count': 0})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/splash'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('splash')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('direction:acupuncture')), findsOneWidget);
    await t.tap(find.byKey(const Key('direction:acupuncture')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/atlas')), findsOneWidget);
    await t.scrollUntilVisible(find.byKey(const Key('tile:/calculators')), 200);
    expect(find.byKey(const Key('tile:/calculators')), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString('direction'), 'acupuncture');
  });

  testWidgets('splash goes on by itself after a few seconds', (t) async {
    SharedPreferences.setMockInitialValues({'onboarding_done': true});
    await t.pumpWidget(appWith(FakeAdapter({}), initial: '/splash'));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });
}
