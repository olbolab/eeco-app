import 'package:eeco_app/core/atlas_offline.dart';
import 'package:eeco_app/core/router.dart';
import 'package:eeco_app/core/secure_cache.dart';
import 'package:eeco_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};
const png = [
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 248, 207, 192, 240, 31, 0, 5, 133, 1, 128, 132, 169, 140, 33, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130
];

// Вигадані дані: реальний вміст атласу постачає коледж.
Map<String, Object?> pkg({String version = 'v1', String name = 'Перша тестова'}) => {
      'version': version,
      'lang': 'uk',
      'generated_at': '2026-12-18T10:00:00+00:00',
      'unchanged': false,
      'meridians': [
        {'code': 'XX', 'element': 'wood', 'name': 'Тестовий меридіан', 'points': 2, 'kind': 'regular'},
      ],
      'categories': [
        {'code': 'cat_a', 'name': 'Категорія А', 'points': 1},
      ],
      'points': [
        {
          'code': 'XX-1', 'meridian': 'XX', 'number': 1, 'pinyin': 'yi', 'hanzi': '一', 'name': name, 'location': 'Текст-заглушка',
          'categories': [{'code': 'cat_a', 'name': 'Категорія А'}],
          'images': [{'id': 5, 'caption': 'Вигаданий підпис', 'author': 'Тест-автор', 'source': 'Архів', 'rights': 'Права коледжу', 'size': 70, 'url': '/atlas/points/XX-1/images/5'}],
          'videos': [],
        },
        {'code': 'XX-2', 'meridian': 'XX', 'number': 2, 'pinyin': 'er', 'hanzi': '二', 'name': 'Друга тестова', 'categories': [], 'images': [], 'videos': []},
      ],
      'images': [{'id': 5, 'url': '/atlas/points/XX-1/images/5', 'size': 70}],
      'images_bytes': 70,
    };

FakeAdapter adapter({Map<String, Object?>? package}) => FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /atlas/package?lang=uk': (200, package ?? pkg()),
    })..raw['GET /atlas/points/XX-1/images/5'] = png;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'atlas_disclaimer_accepted': true}));

  test('local selection matches the server: meridian, category, search by code, pinyin, hanzi and name', () async {
    final store = MemoryCacheStore();
    final off = AtlasOffline(store);
    expect(await off.points('uk'), isNull);
    await off.savePackage('uk', Map<String, dynamic>.from(pkg()));
    expect((await off.points('uk'))!.map((e) => e['code']), ['XX-1', 'XX-2']);
    expect((await off.points('uk', meridian: 'xx'))!.length, 2);
    expect((await off.points('uk', category: 'cat_a'))!.map((e) => e['code']), ['XX-1']);
    expect((await off.points('uk', q: 'xx 2'))!.map((e) => e['code']), ['XX-2']);
    expect((await off.points('uk', q: 'ER'))!.map((e) => e['code']), ['XX-2']);
    expect((await off.points('uk', q: '一'))!.map((e) => e['code']), ['XX-1']);
    expect((await off.points('uk', q: 'перша'))!.map((e) => e['code']), ['XX-1']);
    expect((await off.point('uk', 'xx1'))!['favorite'], isNull);
    expect(await off.point('uk', 'ZZ-9'), isNull);
    await off.clear();
    expect(await off.package('uk'), isNull);
  });

  testWidgets('download stores the package and images; with no network the atlas opens from the copy', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final store = MemoryCacheStore();
    final a = adapter();
    await t.pumpWidget(appWith(a, token: 'tok', cache: store, initial: '/atlas/offline'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('offline-status')), findsOneWidget);
    expect(find.text('Ще не завантажено'), findsOneWidget);
    expect(find.byKey(const Key('offline-delete')), findsNothing);

    await t.tap(find.byKey(const Key('offline-download')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /atlas/package?lang=uk'));
    expect(a.calls, contains('GET /atlas/points/XX-1/images/5'));
    expect(find.text('Завантажено: точок 2, зображень 1'), findsOneWidget);
    expect(find.byKey(const Key('offline-delete')), findsOneWidget);
    expect(store.data.keys, containsAll(['atlas:pkg:uk', 'atlas:img:5', 'atlas:img:index']));

    // Мережі немає: меридіани, пошук, картка точки й зображення беруться з копії.
    a.offline = true;
    final container = ProviderScope.containerOf(t.element(find.byType(EecoApp)));
    container.read(routerProvider).go('/atlas');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('meridian:XX')), findsOneWidget);
    await t.enterText(find.byKey(const Key('atlas-search')), 'er');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('point:XX-2')), findsOneWidget);
    expect(find.byKey(const Key('point:XX-1')), findsNothing);
    await t.enterText(find.byKey(const Key('atlas-search')), '');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('meridian:XX')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('point:XX-1')));
    await t.pumpAndSettle();
    expect(find.text('Текст-заглушка'), findsOneWidget);
    expect(find.byKey(const Key('img:/atlas/points/XX-1/images/5')), findsOneWidget);
    expect(find.text('Тест-автор · Архів · Права коледжу'), findsOneWidget);
  });

  testWidgets('a second run with the same version downloads nothing; a new version replaces the data and drops old images', (t) async {
    final store = MemoryCacheStore();
    final a = adapter();
    await t.pumpWidget(appWith(a, token: 'tok', cache: store, initial: '/atlas/offline'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('offline-download')));
    await t.pumpAndSettle();
    expect(a.calls.where((c) => c.contains('/images/')).length, 1);

    a.routes['GET /atlas/package?lang=uk&version=v1'] = (200, {'version': 'v1', 'unchanged': true});
    await t.tap(find.byKey(const Key('offline-download')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('offline-uptodate')), findsOneWidget);
    expect(a.calls.where((c) => c.contains('/images/')).length, 1); // зображення вдруге не качалось

    final gone = pkg(version: 'v2', name: 'Перейменована');
    gone['points'] = [(gone['points'] as List).first..['images'] = []];
    gone['images'] = [];
    a.routes['GET /atlas/package?lang=uk&version=v1'] = (200, gone);
    await t.tap(find.byKey(const Key('offline-download')));
    await t.pumpAndSettle();
    expect(find.text('Завантажено: точок 1, зображень 0'), findsOneWidget);
    expect(store.data.containsKey('atlas:img:5'), isFalse);
  });

  testWidgets('a failed image keeps what was saved and the next run fetches only the missing part; delete wipes the copy', (t) async {
    final store = MemoryCacheStore();
    final two = pkg();
    (two['points'] as List)[1]['images'] = [{'id': 6, 'url': '/atlas/points/XX-2/images/6', 'size': 70}];
    two['images'] = [
      {'id': 5, 'url': '/atlas/points/XX-1/images/5', 'size': 70},
      {'id': 6, 'url': '/atlas/points/XX-2/images/6', 'size': 70},
    ];
    final a = adapter(package: two);
    await t.pumpWidget(appWith(a, token: 'tok', cache: store, initial: '/atlas/offline'));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('offline-download'))); // зображення 6 ще не віддається: 404
    await t.pumpAndSettle();
    expect(find.byKey(const Key('offline-failed')), findsOneWidget);
    expect(find.byKey(const Key('offline-partial')), findsOneWidget);
    expect(store.data.containsKey('atlas:img:5'), isTrue);

    a.raw['GET /atlas/points/XX-2/images/6'] = png;
    a.routes['GET /atlas/package?lang=uk&version=v1'] = (200, {'version': 'v1', 'unchanged': true});
    final before = a.calls.where((c) => c.endsWith('/images/5')).length;
    await t.tap(find.byKey(const Key('offline-download')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('offline-failed')), findsNothing);
    expect(a.calls.where((c) => c.endsWith('/images/5')).length, before); // 5 уже була
    expect(find.text('Завантажено: точок 2, зображень 2'), findsOneWidget);

    await t.tap(find.byKey(const Key('offline-delete')));
    await t.pumpAndSettle();
    expect(find.text('Ще не завантажено'), findsOneWidget);
    expect(store.data.keys.where((k) => k.startsWith('atlas:')), isEmpty);
  });

  testWidgets('without a copy and without network the atlas still shows the usual error', (t) async {
    final a = FakeAdapter({'GET /me': (200, user)})..offline = true;
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/atlas'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('meridian:XX')), findsNothing);
    expect(find.byType(FilledButton), findsWidgets); // кнопка «Повторити»
  });
}
