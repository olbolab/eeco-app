import 'package:eeco_app/core/texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

FakeAdapter adapter(Map<String, (int, Object?)> extra) => FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /notifications': (200, {'data': []}),
      'GET /seminars': (200, {'data': []}),
      ...extra,
    });

void main() {
  test('TextOverrides parses strings, drops blanks and falls back to built-in', () {
    final o = TextOverrides.fromJson({'lang': 'uk', 'strings': {'appTitle': 'Моя академія', 'empty': '  ', 'n': 5}});
    expect(o.of('appTitle', 'EECO'), 'Моя академія');
    expect(o.of('empty', 'fallback'), 'fallback');
    expect(o.of('n', 'fallback'), 'fallback');
    expect(TextOverrides.fromJson({}).strings, isEmpty);
  });

  testWidgets('home title shows the admin override from /texts', (t) async {
    final a = adapter({'GET /texts?lang=uk': (200, {'lang': 'uk', 'strings': {'appTitle': 'Академія ЕЕСО!'}})});
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    expect(find.text('Академія ЕЕСО!'), findsOneWidget);
  });

  testWidgets('home title keeps the built-in text when /texts fails', (t) async {
    final a = adapter({'GET /texts?lang=uk': (500, {'code': 'x'})});
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    expect(find.text('Академія ЕЕСО!'), findsNothing);
    expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
  });
}
