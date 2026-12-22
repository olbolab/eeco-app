import 'package:eeco_app/core/screen_protector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const _user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

void main() {
  testWidgets('library structure: direction → level → topic opens the filtered list', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, _user),
      'GET /library/materials': (200, {'data': []}),
      'GET /library/materials?category=craniosacral&level=1&topic=%D0%9A%D1%96%D1%81%D1%82%D0%BA%D0%B8': (200, {'data': [{'id': 9, 'title': 'Анатомія черепа', 'type': 'pdf', 'locked': false}]}),
      'GET /library/tree': (200, {'data': [
        {'code': 'craniosacral', 'name': 'Краніосакральна терапія', 'count': 3, 'levels': [
          {'level': 1, 'count': 3, 'topics': [{'topic': 'Кістки', 'count': 2}, {'topic': null, 'count': 1}]},
        ]},
      ]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', extra: [screenProtectorProvider.overrideWithValue(FakeProtector())]));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.menu_book).last);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('library-tree')));
    await t.pumpAndSettle();
    expect(find.text('Краніосакральна терапія (3)'), findsOneWidget);
    await t.tap(find.byKey(const Key('tree-dir:craniosacral')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tree-level:craniosacral:1')));
    await t.pumpAndSettle();
    expect(find.text('Без теми (1)'), findsOneWidget);
    await t.tap(find.byKey(const Key('tree-topic:craniosacral:1:Кістки')));
    await t.pumpAndSettle();
    expect(find.text('Анатомія черепа'), findsOneWidget);
  });
}
