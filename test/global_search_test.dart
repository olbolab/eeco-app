import 'package:eeco_app/features/search/search_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

void main() {
  test('searchQueryOk: two characters, or one hanzi', () {
    expect(searchQueryOk(''), isFalse);
    expect(searchQueryOk(' a '), isFalse);
    expect(searchQueryOk('ab'), isTrue);
    expect(searchQueryOk('肺'), isTrue);
  });

  testWidgets('global search: hint, short query, grouped results with locked item, empty state', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /search?q=kra&lang=uk': (200, {
        'query': 'kra',
        'groups': [
          {'type': 'seminars', 'items': [{'id': 7, 'title': 'Краніосакральна терапія', 'subtitle': 'Київ'}]},
          {'type': 'library', 'items': [{'id': 3, 'title': 'Закритий', 'type': 'pdf', 'locked': true}]},
        ],
      }),
      'GET /search?q=zzz&lang=uk': (200, {'query': 'zzz', 'groups': <Object>[]}),
      'GET /seminars/7': (404, {'code': 'x'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('global-search-button')));
    await t.pumpAndSettle();

    expect(find.text('Введіть щонайменше 2 символи'), findsOneWidget);
    await t.enterText(find.byKey(const Key('global-search')), 'k');
    await t.pump(const Duration(milliseconds: 500));
    expect(a.calls.where((c) => c.startsWith('GET /search')), isEmpty); // закороткий запит не надсилається

    await t.enterText(find.byKey(const Key('global-search')), 'kra');
    await t.pump(const Duration(milliseconds: 100));
    expect(a.calls, isNot(contains('GET /search')));
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('search-group-seminars')), findsOneWidget);
    expect(find.byKey(const Key('search-group-library')), findsOneWidget);
    expect(find.text('Краніосакральна терапія'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);

    await t.enterText(find.byKey(const Key('global-search')), 'zzz');
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('search-empty')), findsOneWidget);
  });
}
