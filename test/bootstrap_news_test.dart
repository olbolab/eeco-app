import 'package:eeco_app/core/bootstrap.dart';
import 'package:eeco_app/core/push.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_test.dart' show user;
import 'helpers.dart';

Map<String, Object?> boot({Map<String, Object?>? modules, List<Map<String, Object?>>? tiles, List<Map<String, Object?>>? blocks, Map<String, String>? min}) => {
      'min_version': min ?? {'ios': '1.0.0', 'android': '1.0.0'},
      'modules': modules ?? {'schedule': true, 'library': true, 'atlas': 'preview', 'calculators': true, 'news': false},
      'home': {
        'tiles': tiles ?? [for (final id in ['schedule', 'library', 'study', 'atlas', 'calculators', 'bioclock', 'news', 'teacher']) {'id': id, 'visible': true}],
        'blocks': blocks ?? [{'type': 'next_seminar', 'enabled': false, 'limit': 1}, {'type': 'news_carousel', 'enabled': false, 'limit': 3}],
      },
    };

FakeAdapter api(Map<String, Object?> b, [Map<String, (int, Object?)> extra = const {}]) => FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /app/bootstrap': (200, b),
      ...extra,
    });

Map<String, Object?> news(int id, String title, {bool pinned = false}) =>
    {'id': id, 'title': title, 'summary': 'Коротко $id', 'image_url': null, 'pinned': pinned, 'published_at': '2027-01-0${id}T10:00:00+02:00', 'cursor': '$id:$id'};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'direction': 'osteopathy'}));

  test('version comparison', () {
    expect(isOlder('1.0.0', '1.0.1'), isTrue);
    expect(isOlder('1.2.0', '1.10.0'), isTrue);
    expect(isOlder('2.0.0', '1.9.9'), isFalse);
    expect(isOlder('1.0.0+5', '1.0.0'), isFalse);
    expect(isOlder('1.0', '1.0.0'), isFalse);
  });

  test('news deep links', () {
    expect(locationForDeeplink('eeco://news/5'), '/news/5');
    expect(locationForDeeplink('eeco://news'), '/news');
    expect(locationForDeeplink('eeco://news/x'), '/news');
  });

  testWidgets('without bootstrap the home looks as before and has no news tile', (t) async {
    final a = FakeAdapter({'GET /me': (200, user), 'GET /notifications/unread-count': (200, {'count': 0})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/home'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
    expect(find.byKey(const Key('tile:/news')), findsNothing);
  });

  testWidgets('bootstrap hides, reorders and previews tiles; news tile appears when the module is on', (t) async {
    final a = api(boot(
      modules: {'schedule': true, 'library': false, 'atlas': 'preview', 'calculators': true, 'news': true},
      tiles: [
        {'id': 'news', 'visible': true},
        {'id': 'schedule', 'visible': true},
        {'id': 'library', 'visible': true},
        {'id': 'atlas', 'visible': true},
        {'id': 'calculators', 'visible': false},
      ],
    ));
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/home'));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('tile:/library')), findsNothing); // модуль вимкнено
    expect(find.byKey(const Key('tile:/calculators')), findsNothing); // плитку сховано
    expect(find.byKey(const Key('tile:/news')), findsOneWidget);
    expect(t.getTopLeft(find.byKey(const Key('tile:/news'))).dx, lessThan(t.getTopLeft(find.byKey(const Key('tile:/seminars'))).dx)); // порядок: новини першими

    // превʼю: плитка є, але веде на «скоро», не в розділ
    await t.tap(find.byKey(const Key('tile:atlas')));
    await t.pumpAndSettle();
    expect(find.text('Скоро'), findsOneWidget);
  });

  testWidgets('home blocks: next registered seminar and the news carousel', (t) async {
    final a = api(
      boot(
        modules: {'news': true},
        blocks: [{'type': 'next_seminar', 'enabled': true, 'limit': 1}, {'type': 'news_carousel', 'enabled': true, 'limit': 2}],
      ),
      {
        'GET /seminars': (200, {'data': [
          {'id': 1, 'title': 'Чужий', 'starts_at': '2099-01-20T10:00:00+02:00', 'city': 'Київ', 'my_registration': null},
          {'id': 2, 'title': 'Мій семінар', 'starts_at': '2099-02-20T10:00:00+02:00', 'city': 'Львів', 'my_registration': 'wait', 'registration': {'status': 'confirmed'}},
        ]}),
        'GET /news?lang=uk': (200, {'data': [news(3, 'Перша'), news(2, 'Друга'), news(1, 'Третя')], 'next_cursor': null}),
      },
    );
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/home'));
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 50));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('block:next_seminar')), matching: find.textContaining('Мій семінар')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('block:news')), matching: find.text('Перша')), findsOneWidget);
    expect(find.text('Третя'), findsNothing); // ліміт 2
  });

  testWidgets('update required: a version below the minimum is blocked, an equal one is not', (t) async {
    final blocked = api(boot(min: {'ios': '9.0.0', 'android': '9.0.0'}));
    await t.pumpWidget(appWith(blocked, token: 'tok', initial: '/home', extra: [appVersionProvider.overrideWith((_) async => '1.0.0')]));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('update-required')), findsOneWidget);
    expect(find.byKey(const Key('tile:/seminars')), findsNothing);

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(appWith(api(boot(min: {'ios': '1.0.0', 'android': '1.0.0'})), token: 'tok', initial: '/home', extra: [appVersionProvider.overrideWith((_) async => '1.0.0')]));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('update-required')), findsNothing);
  });

  testWidgets('news list loads further pages and opens an item; a removed item says so', (t) async {
    final a = api(boot(modules: {'news': true}), {
      'GET /news?lang=uk': (200, {'data': [news(3, 'Перша', pinned: true), news(2, 'Друга')], 'next_cursor': '2:2'}),
      'GET /news?lang=uk&cursor=2%3A2': (200, {'data': [news(1, 'Старіша')], 'next_cursor': null}),
      'GET /news/3?lang=uk': (200, {...news(3, 'Перша'), 'body': 'Повний текст новини'}),
      'GET /news/2?lang=uk': (404, {'code': 'news.not_found'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/news'));
    await t.pumpAndSettle();
    expect(find.text('Перша'), findsOneWidget);
    expect(find.text('Старіша'), findsNothing);

    await t.tap(find.byKey(const Key('news-more')));
    await t.pumpAndSettle();
    expect(find.text('Старіша'), findsOneWidget);
    expect(find.byKey(const Key('news-more')), findsNothing);

    await t.tap(find.byKey(const Key('news:3')));
    await t.pumpAndSettle();
    expect(find.text('Повний текст новини'), findsOneWidget);

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('news:2')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('news-gone')), findsOneWidget);
  });
}
