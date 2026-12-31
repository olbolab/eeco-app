import 'package:eeco_app/core/mini_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Map<String, (int, Object?)> routes({required bool published}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'С', 'last_name': 'Т', 'phone': '+380670000001', 'roles': ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/study': (200, {'level': 0, 'hours_total': 0, 'hours_counting_from': null, 'items': []}),
      'GET /me/certificates': (200, {'data': []}),
      'GET /me/assignments': (200, {'data': []}),
      'GET /me/quizzes': (200, {'data': []}),
      'GET /pages': (200, {'items': published ? [{'slug': 'education-program', 'title': 'Освітня програма'}] : [], 'lang': 'uk'}),
      'GET /pages/education-program': (200, {'slug': 'education-program', 'title': 'Освітня програма', 'markdown': '# Освітня програма\n\n- 3 роки навчання', 'lang': 'uk'}),
    };

void main() {
  testWidgets('study screen opens the education programme page when it is published', (t) async {
    phone(t);
    await t.pumpWidget(appWith(FakeAdapter(routes(published: true)), token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('study-education-program')));
    await t.pumpAndSettle();
    expect(find.textContaining('3 роки навчання', findRichText: true), findsOneWidget);
  });

  testWidgets('study screen has no education programme card while the page is a draft', (t) async {
    phone(t);
    await t.pumpWidget(appWith(FakeAdapter(routes(published: false)), token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('study-education-program')), findsNothing);
  });

  testWidgets('mini markdown shows a link as its text only', (t) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: MiniMarkdown('Див. [WHO Benchmarks](https://www.who.int/publications/i/item/9789241599665) тут.'))));
    expect(find.textContaining('WHO Benchmarks', findRichText: true), findsOneWidget);
    expect(find.textContaining('https://', findRichText: true), findsNothing);
  });
}
