import 'package:eeco_app/core/screen_protector.dart';
import 'package:eeco_app/features/library/interactive_view.dart';
import 'package:eeco_app/features/library/library_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

void main() {
  test('navigation rule: only the first load and in-page anchors are allowed', () {
    expect(interactiveNavigationAllowed('about:blank', loaded: false), isTrue);
    expect(interactiveNavigationAllowed('https://evil.test', loaded: true), isFalse);
    expect(interactiveNavigationAllowed('data:text/html,<script>1</script>', loaded: true), isFalse);
    expect(interactiveNavigationAllowed('about:blank#part2', loaded: true), isTrue);
  });

  testWidgets('interactive material opens as html text in the sandboxed viewer with the watermark overlay', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /library/materials': (200, {'data': [{'id': 8, 'title': 'Вигадана вправа', 'type': 'interactive', 'locked': false}]}),
      'POST /library/materials/8/access': (200, {'url': 'http://x/file/8', 'watermark': {'text': 'Олена П · #1', 'opacity': 0.12}}),
      'POST /library/materials/8/events': (204, null),
    });
    a.raw['GET http://x/file/8'] = '<html><body>ok</body></html>'.codeUnits;
    await t.pumpWidget(appWith(a, token: 'tok', extra: [
      screenProtectorProvider.overrideWithValue(FakeProtector()),
      interactiveViewBuilderProvider.overrideWithValue((html) => Text('HTML:$html', key: const Key('interactive'))),
    ]));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.menu_book).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Вигадана вправа'));
    await t.pumpAndSettle();
    expect(find.text('HTML:<html><body>ok</body></html>'), findsOneWidget);
    expect(find.byKey(const Key('watermark')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
