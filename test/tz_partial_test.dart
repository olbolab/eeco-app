import 'package:eeco_app/core/push.dart';
import 'package:eeco_app/features/calculators/calculators_screen.dart' show dialTimeAt;
import 'package:eeco_app/features/seminars/seminar_filters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_test.dart' show user;
import 'helpers.dart';

Map<String, Object?> sem(int id, String title, {int? seats = 3, bool eligible = true, String? direction}) => {
      'id': id,
      'title': title,
      'starts_at': DateTime(2099, 1, 20, 10).toIso8601String(),
      'ends_at': DateTime(2099, 1, 20, 12).toIso8601String(),
      'city': 'Київ',
      'seats_left': seats,
      'eligible': eligible,
      'direction': direction,
      'my_registration': null,
    };

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Б2: direction goes to the server; "available to me" and "with seats" are applied in the app', () {
    const f = SeminarFilters(direction: 'osteopathy', available: true, withSeats: true);
    expect(f.activeCount, 3);
    expect(seminarsPath(f.toQuery()), '/seminars?direction=osteopathy');
    final items = [(1, true, 3), (2, false, 3), (3, true, 0), (4, true, null as int?)];
    expect(f.applyLocal<(int, bool, int?)>(items, (e) => e.$2, (e) => e.$3).map((e) => e.$1), [1, 4]);
    expect(SeminarFilters.fromJson(f.toJson()).activeCount, 3);
  });

  test('Б2: deep links to devices and free pages', () {
    expect(locationForDeeplink('eeco://devices'), '/devices');
    expect(locationForDeeplink('eeco://page/about-college'), '/pages/about-college');
    expect(locationForDeeplink('eeco://page/A_B'), '/about');
  });

  testWidgets('Б2: chosen filters survive an app restart', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars?direction=acupuncture': (200, {'data': [sem(1, 'Лише голки', direction: 'acupuncture')]}),
      'GET /seminars': (200, {'data': [sem(2, 'Усі')]}),
      'GET /seminars/filters': (200, {'countries': <Object>[], 'cities': <Object>[], 'types': <Object>[], 'teachers': <Object>[]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('open-filters')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('filter-direction:all')));
    await t.tap(find.byKey(const Key('filter-direction:all')));
    await t.pumpAndSettle();
    await t.tap(find.text('Акупунктура і ККМ').last);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('filters-apply')));
    await t.pumpAndSettle();
    expect(find.text('Лише голки'), findsOneWidget);

    // «Перезапуск»: новий застосунок із тими самими налаштуваннями телефона.
    await t.pumpWidget(const SizedBox());
    final b = FakeAdapter({...a.routes});
    await t.pumpWidget(appWith(b, token: 'tok', initial: '/seminars'));
    await t.pumpAndSettle();
    expect(find.text('Лише голки'), findsOneWidget);
    expect(b.calls, contains('GET /seminars?direction=acupuncture'));
  });

  testWidgets('Б2: "with seats" hides full seminars', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': [sem(1, 'Є місця'), sem(2, 'Повний', seats: 0)]}),
      'GET /seminars/filters': (200, {'countries': <Object>[], 'cities': <Object>[], 'types': <Object>[], 'teachers': <Object>[]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars'));
    await t.pumpAndSettle();
    expect(find.text('Повний'), findsOneWidget);
    await t.tap(find.byKey(const Key('open-filters')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('filter-seats')));
    await t.tap(find.byKey(const Key('filter-seats')));
    await t.ensureVisible(find.byKey(const Key('filters-apply')));
    await t.tap(find.byKey(const Key('filters-apply')));
    await t.pumpAndSettle();
    expect(find.text('Є місця'), findsOneWidget);
    expect(find.text('Повний'), findsNothing);
  });

  testWidgets('Б14: a full page of seminars asks for the next page', (t) async {
    final first = [for (var i = 1; i <= 100; i++) sem(i, 'S$i')];
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': first}),
      'GET /seminars?page=2': (200, {'data': [sem(101, 'S101')]}),
      'GET /seminars/filters': (200, {'countries': <Object>[], 'cities': <Object>[], 'types': <Object>[], 'teachers': <Object>[]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars'));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /seminars?page=2'));
  });

  testWidgets('Б14: notifications load older ones with "Show more"', (t) async {
    final first = [for (var i = 200; i > 100; i--) {'id': i, 'category': 'system', 'title': 'N$i', 'body': 'b', 'read': true, 'created_at': '2099-01-01T00:00:00Z'}];
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /notifications': (200, {'data': first}),
      'GET /notifications?before=101': (200, {'data': [{'id': 100, 'category': 'system', 'title': 'Старе', 'body': 'b', 'read': true, 'created_at': '2099-01-01T00:00:00Z'}]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/notifications'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byKey(const Key('notifications-more')), 400, scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('notifications-more')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /notifications?before=101'));
    await t.scrollUntilVisible(find.text('Старе'), 400, scrollable: find.byType(Scrollable).first);
    expect(find.text('Старе'), findsOneWidget);
    expect(find.byKey(const Key('notifications-more')), findsNothing);
  });

  testWidgets('Б8: the seminar card shows the teacher bio', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars/5': (200, {'data': {...sem(5, 'Курс'), 'teacher': {'id': 9, 'name': 'Олена Корол', 'bio': 'Остеопат, 20 років практики.', 'photo_url': null}}}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars/5'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('teacher-bio')), findsOneWidget);
    expect(find.text('Остеопат, 20 років практики.'), findsOneWidget);
  });

  testWidgets('Б6: a free page opens in the app and is listed under About', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /pages': (200, {'items': [{'slug': 'contacts', 'title': 'Контакти коледжу'}]}),
      'GET /pages/contacts': (200, {'slug': 'contacts', 'title': 'Контакти коледжу', 'markdown': 'Пишіть нам: info@example.org', 'html': ''}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/about'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('about-page:contacts')));
    await t.pumpAndSettle();
    expect(find.textContaining('Пишіть нам'), findsOneWidget);
  });

  testWidgets('Б11: hours by year and direction are shown on the education card', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /me/study': (200, {
        'level': 1,
        'hours_total': 14,
        'hours_counting_from': null,
        'items': <Object>[],
        'program': null,
        'card': {
          'hours': {
            'total_done': 14.0,
            'percent': null,
            'categories': {'theory': {'done': 14.0, 'norm': null, 'percent': null}},
            'by_year': [{'year': 2026, 'hours': 6.0}, {'year': 2025, 'hours': 8.0}],
            'by_direction': [{'direction': 'osteopathy', 'hours': 10.0}, {'direction': null, 'hours': 4.0}],
          },
          'exams': <Object>[],
        },
      }),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('hours-year:2025')), findsOneWidget);
    expect(find.byKey(const Key('hours-dir:osteopathy')), findsOneWidget);
  });

  testWidgets('additional seminar hours are shown separately and only when present', (t) async {
    Future<void> open(Map<String, dynamic> hours) async {
      final a = FakeAdapter({
        'GET /me': (200, user),
        'GET /me/study': (200, {
          'level': 1,
          'hours_total': 14,
          'hours_counting_from': null,
          'items': <Object>[],
          'program': null,
          'card': {'hours': hours, 'exams': <Object>[]},
        }),
      });
      await t.pumpWidget(appWith(a, token: 'tok', initial: '/study'));
      await t.pumpAndSettle();
    }

    final base = {
      'total_done': 14.0,
      'percent': null,
      'categories': {'theory': {'done': 14.0, 'norm': null, 'percent': null}},
    };
    await open({...base, 'additional_hours': 10.0});
    expect(find.byKey(const Key('edu-additional-hours')), findsOneWidget);
    await open(base); // старий сервер поля не віддає
    expect(find.byKey(const Key('edu-additional-hours')), findsNothing);
  });

  test('Б7: a tap on the dial maps to a time in 5-minute steps, 00:00 on top, clockwise', () {
    const size = Size(260, 260);
    expect(dialTimeAt(const Offset(130, 0), size), '00:00');
    expect(dialTimeAt(const Offset(260, 130), size), '06:00');
    expect(dialTimeAt(const Offset(130, 260), size), '12:00');
    expect(dialTimeAt(const Offset(0, 130), size), '18:00');
  });

  testWidgets('Б7: tapping the dial picks the time, shows the college meridian texts and "Current time" returns to now', (t) async {
    SharedPreferences.setMockInitialValues({'atlas_disclaimer_accepted': true});
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final def = {
      'code': 'demo',
      'title': 'Demo',
      'inputs': [{'id': 'time', 'type': 'time', 'default': 'now'}],
      'tables': {'clock': {'rows': [{'from': '00:00', 'to': '06:00', 'meridian': 'AAA'}, {'from': '06:00', 'to': '12:00', 'meridian': 'CCC'}, {'from': '12:00', 'to': '24:00', 'meridian': 'BBB'}]}},
      'steps': [{'op': 'time_to_slot', 'in': r'$time', 'table': 'clock', 'out': 'active'}],
      'outputs': [{'id': 'active', 'type': 'meridian', 'display': 'clock_highlight'}],
      'meridians': {'CCC': {'description': {'uk': 'Опис від коледжу', 'en': 'College text'}, 'opposite': 'AAA'}, 'AAA': {'description': {'uk': 'Протилежний опис'}}},
    };
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /calculators/demo': (200, {'code': 'demo', 'version': '1.0.0', 'status': 'published', 'title': 'Demo', 'definition': def}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/calculators/demo'));
    await t.pumpAndSettle();
    await t.tapAt(t.getTopLeft(find.byKey(const Key('dial-tap'))) + const Offset(298, 150));
    await t.pumpAndSettle();
    expect(find.text('06:00'), findsOneWidget);
    expect(find.textContaining('CCC'), findsWidgets);
    expect(find.text('Опис від коледжу'), findsOneWidget);
    expect(find.textContaining('Протилежний меридіан: AAA'), findsOneWidget);
    expect(find.text('Протилежний опис'), findsOneWidget);
    await t.tap(find.byKey(const Key('time-now')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('time-now')), findsNothing);
  });

  testWidgets('Б9: body-area chips filter the atlas and related points open from the card', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({'atlas_disclaimer_accepted': true});
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /atlas/meridians?lang=uk': (200, {'data': [{'code': 'XX', 'element': 'wood', 'name': 'Тестовий', 'points': 2}]}),
      'GET /atlas/categories?lang=uk': (200, {'data': <Object>[]}),
      'GET /atlas/areas': (200, {'data': [{'code': 'hand', 'points': 1}]}),
      'GET /atlas/points?lang=uk&area=hand': (200, {'data': [{'code': 'XX-1', 'name': 'Перша', 'body_area': 'hand'}]}),
      'GET /atlas/points/XX-1?lang=uk': (200, {'code': 'XX-1', 'name': 'Перша', 'favorite': null, 'categories': <Object>[], 'images': <Object>[], 'related': [{'code': 'XX-2', 'name': 'Друга'}]}),
      'GET /atlas/points/XX-2?lang=uk': (200, {'code': 'XX-2', 'name': 'Друга', 'favorite': null, 'categories': <Object>[], 'images': <Object>[]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/atlas'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('area:hand')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /atlas/points?lang=uk&area=hand'));
    await t.tap(find.byKey(const Key('point:XX-1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('related:XX-2')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /atlas/points/XX-2?lang=uk'));
  });
}
