import 'package:eeco_app/core/push.dart';
import 'package:eeco_app/core/router.dart';
import 'package:eeco_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_test.dart' show user;
import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('links map to screens; unknown, foreign and malformed ones fall back to notifications', () {
    expect(locationForDeeplink('eeco://study'), '/study');
    expect(locationForDeeplink('eeco://seminar/7'), '/seminars/7');
    expect(locationForDeeplink('eeco://seminar/abc'), '/seminars');
    expect(locationForDeeplink('eeco://seminar'), '/seminars');
    expect(locationForDeeplink('eeco://calculators'), '/calculators');
    expect(locationForDeeplink('eeco://calculators/birthday'), '/calculators/birthday');
    expect(locationForDeeplink('eeco://atlas'), '/atlas');
    expect(locationForDeeplink('eeco://atlas/point/LU-1'), '/atlas/point/LU-1');
    expect(locationForDeeplink('eeco://atlas/point/../../x'), '/atlas');
    expect(locationForDeeplink('eeco://certificate/12'), '/certificate/12');
    expect(locationForDeeplink('eeco://certificate/abc'), '/study');
    expect(locationForDeeplink('eeco://calculators/a%20b'), '/calculators');
    expect(locationForDeeplink('https://evil.example/study'), '/notifications');
    expect(locationForDeeplink('eeco://nonsense'), '/notifications');
    expect(locationForDeeplink('eeco://material/7'), '/material/7');
    expect(locationForDeeplink('eeco://material/abc'), '/library');
    expect(locationForDeeplink('::not a uri::'), '/notifications');
  });

  testWidgets('an incoming eeco:// link opens the matching screen for a signed-in user', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/study': (200, {'level': 1, 'hours_total': 0, 'items': <Object>[]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();

    final container = ProviderScope.containerOf(t.element(find.byType(EecoApp)));
    container.read(routerProvider).go('eeco://study');
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /me/study'));
    expect(container.read(routerProvider).state.uri.toString(), '/study');
  });

  testWidgets('a link opened while signed out leads to login, not to private data', (t) async {
    await t.pumpWidget(appWith(FakeAdapter({})));
    await t.pumpAndSettle();
    final container = ProviderScope.containerOf(t.element(find.byType(EecoApp)));
    container.read(routerProvider).go('eeco://study');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });
}
