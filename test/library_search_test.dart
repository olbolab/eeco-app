import 'package:eeco_app/features/library/library_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

Map<String, dynamic> m(int id, String title, {bool isNew = false, bool fav = false, bool locked = false}) =>
    {'id': id, 'title': title, 'type': 'pdf', 'locked': locked, 'favorite': fav, 'is_new': isNew, 'last_opened_at': null};

void main() {
  test('libraryPath builds the same URL for the default view and encodes filters', () {
    expect(libraryPath((category: null, q: '', mode: LibraryMode.all, level: null, topic: null)), '/library/materials');
    expect(libraryPath((category: 'teacher_presentations', q: '', mode: LibraryMode.all, level: null, topic: null)), '/library/materials?category=teacher_presentations');
    expect(libraryPath((category: null, q: ' a b&c ', mode: LibraryMode.favorites, level: null, topic: null)), '/library/materials?q=a+b%26c&favorite=1');
    expect(libraryPath((category: null, q: '', mode: LibraryMode.recent, level: null, topic: null)), '/library/materials?recent=1');
    expect(libraryPath((category: 'craniosacral', q: '', mode: LibraryMode.all, level: 1, topic: 'Кістки & м')), '/library/materials?category=craniosacral&level=1&topic=%D0%9A%D1%96%D1%81%D1%82%D0%BA%D0%B8+%26+%D0%BC');
  });

  testWidgets('library: new badge, search, favorites toggle and filter, recent empty state', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /library/materials': (200, {'data': [m(1, 'Свіжий конспект', isNew: true), m(2, 'Старий конспект'), m(3, 'Закритий', locked: true)]}),
      'GET /library/materials?q=old': (200, {'data': [m(2, 'Старий конспект')]}),
      'GET /library/materials?q=zzz': (200, {'data': <Object>[]}),
      'GET /library/materials?favorite=1': (200, {'data': [m(2, 'Старий конспект', fav: true)]}),
      'GET /library/materials?recent=1': (200, {'data': <Object>[]}),
      'PUT /library/materials/2/favorite': (200, {'favorite': true}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.menu_book).last);
    await t.pumpAndSettle();

    // «Нове» лише в одного матеріалу; у закритого немає зірочки
    expect(find.byKey(const Key('new-badge')), findsOneWidget);
    expect(find.byKey(const Key('favorite-1')), findsOneWidget);
    expect(find.byKey(const Key('favorite-3')), findsNothing);

    // додати до вибраного: PUT і повторне завантаження списку
    final before = a.calls.where((c) => c == 'GET /library/materials').length;
    await t.tap(find.byKey(const Key('favorite-2')));
    await t.pumpAndSettle();
    expect(a.calls, contains('PUT /library/materials/2/favorite'));
    expect(a.calls.where((c) => c == 'GET /library/materials').length, before + 1);

    // пошук із затримкою; порожній результат
    await t.enterText(find.byKey(const Key('library-search')), 'old');
    await t.pump(const Duration(milliseconds: 100));
    expect(a.calls, isNot(contains('GET /library/materials?q=old'))); // ще не надіслано
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /library/materials?q=old'));
    expect(find.text('Старий конспект'), findsOneWidget);
    expect(find.text('Свіжий конспект'), findsNothing);

    await t.enterText(find.byKey(const Key('library-search')), 'zzz');
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    expect(find.text('Нічого не знайдено'), findsOneWidget);

    // очистити пошук і показати вибране
    await t.tap(find.byKey(const Key('library-search-clear')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('library-mode-favorites')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /library/materials?favorite=1'));
    expect(find.text('Старий конспект'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);

    // «Нещодавні» без відкритих матеріалів
    await t.tap(find.byKey(const Key('library-mode-recent')));
    await t.pumpAndSettle();
    expect(find.text('Ви ще не відкривали матеріалів'), findsOneWidget);
  });
}
