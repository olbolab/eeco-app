import 'package:eeco_app/core/push.dart';
import 'package:eeco_app/features/seminars/seminars.dart' show urlOpenerProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show user;
import 'helpers.dart';

/// Док. 57: вимоги ТЗ поза основною таблицею.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  FakeAdapter adapter(String link) => FakeAdapter({
        'GET /me': (200, user),
        'GET /notifications/unread-count': (200, {'count': 1}),
        'GET /notifications': (200, {'data': [{'id': 1, 'title': 'Тема', 'body': 'Текст', 'read': false, 'deeplink': link}]}),
        'POST /notifications/1/read': (204, null),
        'GET /me/study': (200, {'level': 1, 'hours_total': 0, 'items': <Object>[]}),
        'GET /library/materials?id=7': (200, {'data': []}),
      });

  testWidgets('tapping a notification with an https link opens it in the browser', (t) async {
    final opened = <Uri>[];
    await t.pumpWidget(appWith(adapter('https://osteoukr.com/a'), token: 'tok', initial: '/notifications', extra: [
      urlOpenerProvider.overrideWithValue((u) async {
        opened.add(u);
        return true;
      }),
    ]));
    await t.pumpAndSettle();
    await t.tap(find.text('Тема'));
    await t.pumpAndSettle();
    expect(opened, [Uri.parse('https://osteoukr.com/a')]);
  });

  testWidgets('tapping a notification with a material link asks the server for that material', (t) async {
    final a = adapter('eeco://material/7');
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/notifications'));
    await t.pumpAndSettle();
    await t.tap(find.text('Тема'));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /library/materials?id=7'));
    expect(find.byKey(const Key('material-missing')), findsOneWidget);
  });

  testWidgets('push permission is asked only after an explanation, from the home screen', (t) async {
    final a = adapter('');
    a.routes['PUT /devices/current/push-token'] = (204, null);
    final gw = AskingGateway();
    await t.pumpWidget(appWith(a, token: 'tok', extra: [pushGatewayProvider.overrideWithValue(gw)]));
    await t.pumpAndSettle();
    expect(gw.asked, 0);
    expect(find.byKey(const Key('push-prompt')), findsOneWidget);

    await t.tap(find.byKey(const Key('push-allow')));
    await t.pumpAndSettle();
    expect(gw.asked, 1);
    expect(a.bodies['PUT /devices/current/push-token'], {'token': 'fcm-1'});
    expect(find.byKey(const Key('push-prompt')), findsNothing);
  });

  testWidgets('"later" hides the push explanation and it does not come back', (t) async {
    final gw = AskingGateway();
    for (var run = 0; run < 2; run++) {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(appWith(adapter(''), token: 'tok', extra: [pushGatewayProvider.overrideWithValue(gw)]));
      await t.pumpAndSettle();
      if (run == 0) {
        await t.tap(find.byKey(const Key('push-later')));
        await t.pumpAndSettle();
      }
      expect(find.byKey(const Key('push-prompt')), findsNothing);
    }
    expect(gw.asked, 0);
  });

  testWidgets('a coordinator has a "my branch" tile that opens the web panel; a student has none', (t) async {
    final opened = <Uri>[];
    for (final role in ['student', 'branch_coordinator']) {
      final a = adapter('');
      a.routes['GET /me'] = (200, {...user, 'roles': [role]});
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(appWith(a, token: 'tok', extra: [
        urlOpenerProvider.overrideWithValue((u) async {
          opened.add(u);
          return true;
        }),
      ]));
      await t.pumpAndSettle();
      final tile = find.byKey(const Key('tile:branch'));
      if (role == 'student') {
        expect(tile, findsNothing);
      } else {
        await t.scrollUntilVisible(tile, 200, scrollable: find.byType(Scrollable).first);
        await t.tap(tile);
        await t.pumpAndSettle();
      }
    }
    expect(opened.single.path, '/admin');
  });

  testWidgets('unread badge is capped at 99+', (t) async {
    final a = adapter('');
    a.routes['GET /notifications/unread-count'] = (200, {'count': 250});
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    expect(find.text('99+'), findsOneWidget);
  });

  testWidgets('with a large system font the theme title is not squeezed by its list', (t) async {
    t.view.physicalSize = const Size(360, 1600);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(appWith(adapter(''), token: 'tok', initial: '/profile'));
    await t.pumpAndSettle();
    final tile = find.byKey(const Key('theme-mode'));
    final title = find.descendant(of: tile, matching: find.byType(Text)).first;
    expect(t.getSize(title).width, greaterThan(200));
  });

  testWidgets('a mistake in my data can be reported from "My data"', (t) async {
    final a = adapter('');
    a.routes['GET /me/data-requests'] = (200, <Object>[]);
    a.routes['POST /me/data-correction'] = (201, {'id': 1, 'status': 'new'});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/my-data'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byKey(const Key('report-mistake')), 200, scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('report-mistake')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('mistake-text')), 'Не той рік');
    await t.pump();
    await t.tap(find.byKey(const Key('mistake-send')));
    await t.pumpAndSettle();
    expect(a.bodies['POST /me/data-correction'], {'note': 'Не той рік'});
  });
}

/// Дозвіл ще не наданий: токен з'являється лише після явного запиту.
class AskingGateway implements PushGateway {
  int asked = 0;
  bool granted = false;
  @override
  Future<String?> start() async => granted ? 'fcm-1' : null;
  @override
  Future<bool> needsPermission() async => !granted;
  @override
  Future<bool> requestPermission() async {
    asked++;
    return granted = true;
  }

  @override
  Stream<String> get tokenRefreshed => const Stream.empty();
  @override
  Stream<PushMessage> get foreground => const Stream.empty();
  @override
  Stream<PushMessage> get opened => const Stream.empty();
}
