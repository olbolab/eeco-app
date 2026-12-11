import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

// Вымышленные данные: названия категорий и содержимое точек поставляет колледж.
Map<String, (int, Object?)> routes() => {
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /atlas/meridians?lang=uk': (200, {'data': [{'code': 'XX', 'element': 'wood', 'name': 'Тестовий меридіан', 'points': 2}]}),
      'GET /atlas/categories?lang=uk': (200, {'data': [{'code': 'cat_a', 'name': 'Категорія А', 'points': 1}, {'code': 'cat_b', 'name': 'Категорія Б', 'points': 0}]}),
      'GET /atlas/points?lang=uk&category=cat_a': (200, {'data': [{'code': 'XX-1', 'name': 'Перша тестова', 'pinyin': 'yi'}]}),
      'GET /atlas/points?lang=uk&category=cat_b': (200, {'data': []}),
      'GET /atlas/points/XX-1?lang=uk': (200, {
        'code': 'XX-1', 'name': 'Перша тестова', 'pinyin': 'yi', 'location': 'Текст-заглушка',
        'categories': [{'code': 'cat_a', 'name': 'Категорія А'}],
        'images': [{'id': 5, 'caption': 'Вигаданий підпис', 'author': 'Тест-автор', 'source': 'Архів', 'rights': 'Авторське право коледжу', 'url': '/atlas/points/XX-1/images/5'}],
        'favorite': null,
        'translation': 'Умовне значення', 'landmarks': 'Текст-заглушка орієнтирів', 'indications': 'Текст-заглушка показань',
        'videos': [{'url': 'https://example.test/v', 'caption': 'Вигадане відео'}],
      }),
      'PUT /me/atlas/favorites/XX-1': (200, {'favorite': true, 'note': null}),
      'DELETE /me/atlas/favorites/XX-1': (204, null),
      'GET /me/atlas/favorites?lang=uk': (200, {'data': []}),
    };

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'atlas_disclaimer_accepted': true}));

  testWidgets('category chips filter points; image and category chip show on the point card', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = FakeAdapter(routes());
    // 1x1 PNG
    a.raw['GET /atlas/points/XX-1/images/5'] = [
      137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 248, 207, 192, 240, 31, 0, 5, 133, 1, 128, 132, 169, 140, 33, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130
    ];
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/atlas')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cat:cat_a')), findsOneWidget);
    await t.tap(find.byKey(const Key('cat:cat_a')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /atlas/points?lang=uk&category=cat_a'));
    await t.tap(find.byKey(const Key('point:XX-1')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('pcat:cat_a')), findsOneWidget);
    expect(a.calls, contains('GET /atlas/points/XX-1/images/5'));
    expect(find.text('Вигаданий підпис'), findsOneWidget);
    expect(find.byKey(const Key('point-translation')), findsOneWidget);
    expect(find.text('Текст-заглушка орієнтирів'), findsOneWidget);
    expect(find.text('Текст-заглушка показань'), findsOneWidget);
    expect(find.byKey(const Key('pvideo:https://example.test/v')), findsOneWidget);
    expect(find.byKey(const Key('img:/atlas/points/XX-1/images/5')), findsOneWidget);
    expect(find.text('Тест-автор · Архів · Авторське право коледжу'), findsOneWidget);
  });

  testWidgets('favorite: star adds, note is edited and saved, favorites list shows it', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final r = routes();
    final a = FakeAdapter(r);
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/atlas')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('cat:cat_a')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('point:XX-1')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('note-card')), findsNothing);

    // сервер после добавления вернёт избранное
    r['GET /atlas/points/XX-1?lang=uk'] = (200, {'code': 'XX-1', 'name': 'Перша тестова', 'pinyin': 'yi', 'categories': [], 'images': [], 'favorite': {'note': null}});
    await t.tap(find.byKey(const Key('fav-toggle')));
    await t.pumpAndSettle();
    expect(a.calls, contains('PUT /me/atlas/favorites/XX-1'));
    expect(find.byKey(const Key('note-card')), findsOneWidget);

    await t.tap(find.byKey(const Key('note-card')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('note-field')), 'моя нотатка');
    await t.tap(find.byKey(const Key('note-save')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /me/atlas/favorites/XX-1'], {'note': 'моя нотатка'});

    r['GET /me/atlas/favorites?lang=uk'] = (200, {'data': [{'code': 'XX-1', 'name': 'Перша тестова', 'note': 'моя нотатка'}]});
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('atlas-favorites')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('fav:XX-1')), findsOneWidget);
    expect(find.text('моя нотатка'), findsOneWidget);
  });

  testWidgets('empty favorites explain how to add', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(appWith(FakeAdapter(routes()), token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/atlas')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('atlas-favorites')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('fav-empty')), findsOneWidget);
  });
}
