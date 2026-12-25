import 'package:eeco_app/core/app_lock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_test.dart' show user;
import 'helpers.dart';

class FakeBiometric implements BiometricAuth {
  FakeBiometric({this.available = true, this.accept = true});
  bool available, accept;
  int asked = 0;
  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<bool> authenticate(String reason) async {
    asked++;
    return accept;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  FakeAdapter api() => FakeAdapter({'GET /me': (200, user), 'GET /notifications/unread-count': (200, {'count': 0})});

  testWidgets('switch is hidden without biometrics, shown with them; enabling asks for confirmation first', (t) async {
    final bio = FakeBiometric(available: false);
    await t.pumpWidget(appWith(api(), token: 'tok', initial: '/profile', extra: [biometricAuthProvider.overrideWithValue(bio)]));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('biometric-lock')), findsNothing);

    bio.available = true;
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(appWith(api(), token: 'tok', initial: '/profile', extra: [biometricAuthProvider.overrideWithValue(bio)]));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byKey(const Key('biometric-lock')), 100);
    await t.ensureVisible(find.byKey(const Key('biometric-lock'))); // пункт у групі, довша сторінка профілю
    await t.pumpAndSettle();
    bio.accept = false;
    await t.tap(find.byKey(const Key('biometric-lock')));
    await t.pumpAndSettle();
    expect(bio.asked, 1);
    expect((await SharedPreferences.getInstance()).getBool('biometric_lock'), isNull); // не подтвердил — не включилось

    bio.accept = true;
    await t.tap(find.byKey(const Key('biometric-lock')));
    await t.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getBool('biometric_lock'), isTrue);
  });

  testWidgets('cold start with the lock on: locked until biometrics succeed', (t) async {
    SharedPreferences.setMockInitialValues({'biometric_lock': true});
    final bio = FakeBiometric(accept: false);
    await t.pumpWidget(appWith(api(), token: 'tok', extra: [biometricAuthProvider.overrideWithValue(bio)]));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('lock-screen')), findsOneWidget);
    expect(bio.asked, 1); // запрос открылся сам

    bio.accept = true;
    await t.tap(find.byKey(const Key('unlock')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('lock-screen')), findsNothing);
  });

  testWidgets('returning from background: short absence keeps the app open, a long one locks it', (t) async {
    SharedPreferences.setMockInitialValues({'biometric_lock': true});
    var now = DateTime(2027, 1, 1, 10);
    final bio = FakeBiometric();
    await t.pumpWidget(appWith(api(), token: 'tok', extra: [biometricAuthProvider.overrideWithValue(bio), lockClockProvider.overrideWithValue(() => now)]));
    await t.pumpAndSettle(); // холодный старт → разблокировано биометрией
    expect(find.byKey(const Key('lock-screen')), findsNothing);

    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(const Duration(seconds: 20));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('lock-screen')), findsNothing);

    bio.accept = false;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(const Duration(minutes: 5));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('lock-screen')), findsOneWidget);
  });

  testWidgets('sign out is always available on the lock screen', (t) async {
    SharedPreferences.setMockInitialValues({'biometric_lock': true});
    final a = api()..routes['POST /auth/logout'] = (204, null);
    await t.pumpWidget(appWith(a, token: 'tok', extra: [biometricAuthProvider.overrideWithValue(FakeBiometric(accept: false))]));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('lock-sign-out')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('lock-screen')), findsNothing);
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });

  testWidgets('without the setting the app never locks', (t) async {
    final bio = FakeBiometric();
    await t.pumpWidget(appWith(api(), token: 'tok', extra: [biometricAuthProvider.overrideWithValue(bio)]));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('lock-screen')), findsNothing);
    expect(bio.asked, 0);
  });
}
