import 'package:eeco_app/core/screen_protector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

void main() {
  testWidgets('library tile shows author, topic and tags; a text material opens in the app', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, _user),
      'GET /library/materials': (200, {'data': [{'id': 7, 'title': 'Конспект', 'type': 'text', 'locked': false, 'author': 'Д-р Сатерленд', 'topic': 'Кістки', 'tags': ['череп', 'шви']}]}),
      'POST /library/materials/7/access': (200, {'url': null, 'body': 'Перший абзац.\n\nДругий.', 'watermark': {'text': 'Олена П · #1', 'opacity': 0.12}}),
      'POST /library/materials/7/events': (204, null),
    });
    await t.pumpWidget(appWith(a, token: 'tok', extra: [screenProtectorProvider.overrideWithValue(FakeProtector())]));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.menu_book).last);
    await t.pumpAndSettle();
    expect(find.text('Текст · Д-р Сатерленд · Кістки\n#череп #шви'), findsOneWidget);
    await t.tap(find.text('Конспект'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('text-material')), findsOneWidget);
    expect(find.textContaining('Другий.'), findsOneWidget);
    expect(find.byKey(const Key('watermark')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
