import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:eeco_app/core/location.dart';
import 'package:eeco_app/features/seminars/seminars.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'seminar_schedule_test.dart' show user, sem;

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// Сервер із увімкненою геоперевіркою: без координат відповідає location_required, далеко — too_far.
class GeoAdapter extends FakeAdapter {
  GeoAdapter(super.routes, {this.far = false});
  final bool far;
  final posts = <Map>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<List<int>>? body, Future<void>? cancel) {
    if ('${o.method} ${o.path}' == 'POST /me/attendance/code') {
      final d = Map<String, dynamic>.from(o.data as Map);
      posts.add(d);
      final r = !d.containsKey('lat') ? (422, {'code': 'attendance.location_required'}) : (far ? (422, {'code': 'attendance.too_far'}) : (200, {'seminar_id': 5}));
      return Future.value(ResponseBody.fromString(jsonEncode(r.$2), r.$1, headers: {Headers.contentTypeHeader: ['application/json']}));
    }
    return super.fetch(o, body, cancel);
  }
}

Map<String, (int, Object?)> studyRoutes({Map? graduate}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'А', 'last_name': 'Б', 'phone': '+380670000001', 'roles': ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/study': (200, {
        'level': 1, 'hours_total': 10, 'hours_counting_from': null, 'items': [],
        'program': {'name': 'Остеопатія', 'level': {'name': '1'}, 'norms': {'total': 100}},
        'card': {'hours': {'categories': <String, dynamic>{}, 'percent': 10, 'total_done': 10}, 'exams': [], 'graduate': ?graduate},
      }),
      'GET /me/certificates': (200, {'data': []}),
      'GET /me/assignments': (200, {'data': []}),
    };

Future<void> checkIn(WidgetTester t) async {
  await t.tap(find.byKey(const Key('study-checkin')));
  await t.pumpAndSettle();
  await t.enterText(find.byKey(const Key('checkin-code')), '123456');
  await t.tap(find.byKey(const Key('checkin-send')));
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('shown start follows the venue wall time, not the device clock (Kyiv midnight must stay 25.12)', () {
    final s = Seminar.fromJson({
      'id': 1,
      'title': 'Висцеральна 3 Київ',
      'starts_at': '2026-12-24T22:00:00+00:00', // північ 25.12 за Києвом
      'venue_time': {'timezone': 'Europe/Kyiv', 'offset_minutes': 120, 'starts_at_local': '2026-12-25T00:00:00', 'ends_at_local': null},
    });
    expect([s.shownStart!.year, s.shownStart!.month, s.shownStart!.day, s.shownStart!.hour], [2026, 12, 25, 0]);
    final noVenue = Seminar.fromJson({'id': 2, 'title': 'x', 'starts_at': '2026-12-24T22:00:00+00:00'});
    expect(noVenue.shownStart, noVenue.startsAt);
  });

  test('venue time parses wall time and formats the UTC offset', () {
    final vt = SeminarVenueTime.fromJson({'timezone': 'Europe/Kyiv', 'offset_minutes': 120, 'starts_at_local': '2099-01-20T10:00:00', 'ends_at_local': '2099-01-20T18:00:00'})!;
    expect(vt.start.hour, 10);
    expect(vt.utcLabel, 'UTC+2');
    expect(SeminarVenueTime.fromJson({'timezone': 'Asia/Kolkata', 'offset_minutes': 330, 'starts_at_local': '2099-01-20T10:00:00'})!.utcLabel, 'UTC+5:30');
    expect(SeminarVenueTime.fromJson({'timezone': 'America/New_York', 'offset_minutes': -300, 'starts_at_local': '2099-01-20T10:00:00'})!.utcLabel, 'UTC−5');
    expect(SeminarVenueTime.fromJson(null), isNull);
  });

  testWidgets('seminar page shows venue time with zone (main time is the venue time, no device-zone hint), and formatted description', (t) async {
    phone(t);
    final start = DateTime(2099, 1, 20, 10);
    // Зміщення, якого напевно немає в пристрої тесту: +13 год.
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars/7': (200, {
        'data': {
          ...sem(7, 'Краніосакральна терапія', start, end: DateTime(2099, 1, 20, 18)),
          'venue_time': {'timezone': 'Pacific/Auckland', 'offset_minutes': 780, 'starts_at_local': '2099-01-20T10:00:00', 'ends_at_local': '2099-01-20T18:00:00'},
          'description': '## Програма\n\n1. Перший день\n2. Другий день\n\n- пункт **важливий**',
          'changes': [],
        },
      }),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars/7'));
    await t.pumpAndSettle();

    expect(find.textContaining('10:00–18:00 (Pacific/Auckland, UTC+13)'), findsOneWidget);
    expect(find.byKey(const Key('seminar-time-differs')), findsNothing);
    expect(find.textContaining('10:00'), findsWidgets); // головний час — місцевий для місця проведення, не годинник пристрою
    expect(find.text('Програма'), findsOneWidget);
    expect(find.text('Перший день'), findsOneWidget);
    expect(find.text('1.  '), findsOneWidget);
    expect(find.text('2.  '), findsOneWidget);
  });

  testWidgets('without venue time from the server the seminar page has no time-zone row', (t) async {
    phone(t);
    final a = FakeAdapter({'GET /me': (200, user), 'GET /seminars/7': (200, {'data': {...sem(7, 'Семінар', DateTime(2099, 1, 20, 10)), 'changes': []}})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars/7'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('seminar-venue-time')), findsNothing);
  });

  testWidgets('check-in asks for location only when the server requires it, then retries with coordinates', (t) async {
    phone(t);
    final a = GeoAdapter(studyRoutes());
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/study', extra: [
      locationProvider.overrideWithValue(() async => (lat: 50.45, lng: 30.52)),
    ]));
    await t.pumpAndSettle();
    await checkIn(t);
    expect(a.posts, [
      {'code': '123456'},
      {'code': '123456', 'lat': 50.45, 'lng': 30.52},
    ]);
    expect(find.text('Присутність відмічено'), findsOneWidget);
  });

  testWidgets('check-in explains when location access is denied or the venue is too far', (t) async {
    phone(t);
    final denied = GeoAdapter(studyRoutes());
    await t.pumpWidget(appWith(denied, token: 'tok', initial: '/study', extra: [locationProvider.overrideWithValue(() async => null)]));
    await t.pumpAndSettle();
    await checkIn(t);
    expect(denied.posts, hasLength(1));
    expect(find.textContaining('потрібне ваше місцезнаходження'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    final far = GeoAdapter(studyRoutes(), far: true);
    await t.pumpWidget(appWith(far, token: 'tok', initial: '/study', extra: [locationProvider.overrideWithValue(() async => (lat: 1.0, lng: 2.0))]));
    await t.pumpAndSettle();
    await checkIn(t);
    expect(find.text('Ви надто далеко від місця семінару, щоб відмітитися'), findsOneWidget);
  });

  testWidgets('graduate block shows the year and opens the continuing-education courses', (t) async {
    phone(t);
    final a = FakeAdapter({
      ...studyRoutes(graduate: {'is_graduate': true, 'year': 2025, 'program': 'Остеопатія', 'certificates': 2, 'courses_available': 1}),
      'GET /app/bootstrap': (200, {'modules': {'courses': true}, 'home': {'tiles': [], 'blocks': []}}),
      'GET /courses?lang=uk&audience=alumni': (200, {
        'data': [
          {'id': 9, 'title': 'Курс для випускників', 'description': null, 'locked': false, 'lessons': 1, 'progress': {'total': 1, 'done': 0, 'percent': 0, 'completed': false}},
        ]
      }),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    expect(find.text('Випускник, 2025'), findsOneWidget);
    expect(find.text('Сертифікатів: 2'), findsOneWidget);
    await t.tap(find.byKey(const Key('graduate-courses')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /courses?lang=uk&audience=alumni'));
    expect(find.byKey(const Key('course:9')), findsOneWidget);
  });

  testWidgets('non-graduates see no graduate block', (t) async {
    phone(t);
    final a = FakeAdapter(studyRoutes(graduate: {'is_graduate': false}));
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('graduate-card')), findsNothing);
  });
}
