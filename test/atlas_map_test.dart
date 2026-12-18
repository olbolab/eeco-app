import 'package:eeco_app/core/atlas_offline.dart';
import 'package:eeco_app/core/router.dart';
import 'package:eeco_app/core/secure_cache.dart';
import 'package:eeco_app/features/atlas/atlas_map_screen.dart';
import 'package:eeco_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'atlas_offline_test.dart' show pkg, png;
import 'helpers.dart';

const _user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

// Вигадані дані: реальні зображення й розмітку постачає коледж.
Map<String, Object?> _map({bool demo = true}) => {
      'code': 'body-front', 'title': 'Тестова карта', 'description': null, 'demo': demo, 'width': 100, 'height': 200,
      'author': 'Тест-автор', 'source': null, 'rights': 'Права коледжу',
      'image': {'url': '/atlas/maps/body-front/image', 'size': 70},
      'marks': [
        {'id': 11, 'kind': 'point', 'x': 0.5, 'y': 0.9, 'shape': null, 'label': 'Перша', 'point': 'XX-1'},
        {'id': 12, 'kind': 'area', 'x': null, 'y': null, 'shape': [[0.1, 0.1], [0.9, 0.1], [0.9, 0.5], [0.1, 0.5]], 'label': 'Зона', 'point': 'XX-2'},
        {'id': 13, 'kind': 'label', 'x': 0.3, 'y': 0.7, 'shape': null, 'label': 'Просто підпис', 'point': null},
      ],
    };

FakeAdapter _adapter({String atlas2d = 'on'}) => FakeAdapter({
      'GET /me': (200, _user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /app/bootstrap': (200, {'modules': {'atlas2d': atlas2d == 'on' ? true : (atlas2d == 'off' ? false : atlas2d)}}),
      'GET /atlas/maps?lang=uk': (200, {'data': [{..._map()..remove('marks'), 'marks_count': 3}]}),
      'GET /atlas/maps/body-front?lang=uk': (200, _map()),
      'GET /atlas/points/XX-1?lang=uk': (200, {'code': 'XX-1', 'name': 'Перша тестова', 'element': 'wood'}),
      'GET /atlas/points/XX-2?lang=uk': (200, {'code': 'XX-2', 'name': 'Друга тестова', 'element': 'wood'}),
      'GET /atlas/meridians?lang=uk': (200, {'data': []}),
      'GET /atlas/categories?lang=uk': (200, {'data': []}),
    })..raw['GET /atlas/maps/body-front/image'] = png;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'atlas_disclaimer_accepted': true}));

  test('point in polygon', () {
    final sq = [[0.1, 0.1], [0.9, 0.1], [0.9, 0.5], [0.1, 0.5]];
    expect(pointInPolygon(0.5, 0.3, sq), isTrue);
    expect(pointInPolygon(0.5, 0.7, sq), isFalse);
    expect(pointInPolygon(0.05, 0.3, sq), isFalse);
  });

  testWidgets('list shows maps with a demo mark; tap opens the viewer with credits and demo notice', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(appWith(_adapter(), token: 'tok', initial: '/atlas/maps'));
    await t.pumpAndSettle();
    expect(find.text('Тестова карта'), findsOneWidget);
    expect(find.text('демо · Позначок: 3'), findsOneWidget);
    await t.tap(find.byKey(const Key('map:body-front')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('map-demo')), findsOneWidget);
    expect(find.byKey(const Key('map-viewer')), findsOneWidget);
    expect(find.text('Тест-автор · Права коледжу'), findsOneWidget);
    expect(find.text('Просто підпис'), findsOneWidget);
    expect(find.text('Зона'), findsOneWidget);
  });

  testWidgets('tap on a point marker, on an area and on a free label', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = _adapter();
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/atlas/maps/body-front'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('mark:11')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /atlas/points/XX-1?lang=uk'));
    expect(find.text('Перша тестова'), findsWidgets);

    final container = ProviderScope.containerOf(t.element(find.byType(EecoApp)));
    container.read(routerProvider).go('/atlas/maps/body-front');
    await t.pumpAndSettle();
    final stage = t.getRect(find.byKey(const Key('map-stage')));
    await t.tapAt(Offset(stage.left + stage.width * .5, stage.top + stage.height * .3));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /atlas/points/XX-2?lang=uk'));

    container.read(routerProvider).go('/atlas/maps/body-front');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('mark:13')));
    await t.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.descendant(of: find.byType(SnackBar), matching: find.text('Просто підпис')), findsOneWidget);
  });

  testWidgets('the entry in the atlas is hidden while the module is off', (t) async {
    await t.pumpWidget(appWith(_adapter(atlas2d: 'off'), token: 'tok', initial: '/atlas'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('atlas-offline')), findsOneWidget);
    expect(find.byKey(const Key('atlas-maps')), findsNothing);
  });

  testWidgets('the entry in the atlas appears in preview', (t) async {
    await t.pumpWidget(appWith(_adapter(atlas2d: 'preview'), token: 'tok', initial: '/atlas'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('atlas-maps')), findsOneWidget);
  });

  testWidgets('offline download stores the map file; with no network the list and viewer work from the copy', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final store = MemoryCacheStore();
    final withMaps = pkg()..['maps'] = [_map()];
    final a = _adapter()..routes['GET /atlas/package?lang=uk'] = (200, withMaps);
    a.raw['GET /atlas/points/XX-1/images/5'] = png;
    await t.pumpWidget(appWith(a, token: 'tok', cache: store, initial: '/atlas/offline'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('offline-download')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /atlas/maps/body-front/image'));
    expect(find.text('Завантажено: точок 2, зображень 2'), findsOneWidget);
    expect(store.data.keys, containsAll(['atlas:mapimg:index', 'atlas:mapimg:body-front']));

    a.offline = true;
    final container = ProviderScope.containerOf(t.element(find.byType(EecoApp)));
    container.read(routerProvider).go('/atlas/maps');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('map:body-front')), findsOneWidget);
    await t.tap(find.byKey(const Key('map:body-front')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('map-viewer')), findsOneWidget);
    expect(find.byKey(const Key('mark:11')), findsOneWidget);

    // Видалення копії стирає й файли карт.
    await AtlasOffline(store).clear();
    expect(store.data.keys.where((k) => k.contains('mapimg')), isEmpty);
  });
}
