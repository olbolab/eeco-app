import 'package:eeco_app/features/seminars/seminars.dart';
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show user;
import 'helpers.dart';

Widget _list(List<Seminar> items) => ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ListView(children: [for (final s in items) SeminarCard(s)])),
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('home: the cabinet card is as wide as the tile grid', (t) async {
    final routes = {
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /app/bootstrap': (200, {'home': {'tiles': <dynamic>[]}}),
      'GET /me/study': (200, {'level': 1, 'hours_total': 0, 'items': <dynamic>[], 'card': {'hours': {'percent': null}}}),
    };
    t.view.physicalSize = const Size(360 * 2, 800 * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(appWith(FakeAdapter(routes), token: 'tok'));
    await t.pumpAndSettle();
    final card = t.getRect(find.byKey(const Key('cabinet-card')));
    // Поля сітки плиток — 16 з обох боків: картка має збігатися з ними, а не стискатися до тексту.
    expect(card.left, 16);
    expect(card.right, 360 - 16);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('seminar cards: main action sits in the same place whatever its label (font x$scale)', (t) async {
      t.view.physicalSize = const Size(360 * 2, 1600 * 2);
      t.view.devicePixelRatio = 2;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(() {
        t.view.reset();
        t.platformDispatcher.clearAllTestValues();
      });
      final a = Seminar(id: 1, title: 'A', startsAt: DateTime(2027, 1, 7, 12), seatsLeft: 10);
      final b = Seminar(id: 2, title: 'B', startsAt: DateTime(2027, 1, 21, 12), seatsLeft: 12, registrationMode: 'waitlist');
      await t.pumpWidget(_list([a, b]));
      await t.pumpAndSettle();
      final ra = t.getRect(find.byKey(const Key('register:1')));
      final rb = t.getRect(find.byKey(const Key('register:2')));
      expect(ra.left, rb.left);
      expect(ra.width, rb.width);
      expect(t.getRect(find.byKey(const Key('calendar:1'))).top, greaterThanOrEqualTo(ra.bottom));
      expect(t.takeException(), isNull);
    });
  }

  test('joinDetails keeps the dot with the previous word', () {
    expect(joinDetails(['a', null, '', 'b', 'c']), 'a\u00A0· b\u00A0· c');
  });
}
