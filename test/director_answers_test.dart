import 'package:eeco_app/core/bootstrap.dart';
import 'package:eeco_app/core/config.dart';
import 'package:eeco_app/core/directions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show user;
import 'helpers.dart';

void main() {
  test('відповіді директора 24.12.2026: групи вимкнені, поки сервер не ввімкне, мови bg/cs/pl приховані', () {
    expect(Bootstrap.empty.stateOf('groups'), 'off');
    expect(Bootstrap.empty.stateOf('schedule'), 'on');
    expect(AppConfig.hiddenLocales, {'bg', 'cs', 'pl'});
  });

  testWidgets('обидва напрями показуються у виборі; сховати можна через hiddenDirections', (t) async {
    expect(hiddenDirections, isEmpty);
    SharedPreferences.setMockInitialValues({});
    final a = FakeAdapter({'GET /me': (200, user), 'GET /notifications/unread-count': (200, {'count': 0})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/directions'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('direction:osteopathy')), findsOneWidget);
    expect(find.byKey(const Key('direction:acupuncture')), findsOneWidget);
  });

  testWidgets('приховану акупунктуру можна повернути в схованому стані: вибір пропускається', (t) async {
    hiddenDirections = {'acupuncture'};
    addTearDown(() => hiddenDirections = {});
    SharedPreferences.setMockInitialValues({});
    final a = FakeAdapter({'GET /me': (200, user), 'GET /notifications/unread-count': (200, {'count': 0})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/directions'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('direction:acupuncture')), findsNothing);
    expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
  });
}
