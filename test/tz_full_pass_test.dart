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
}
