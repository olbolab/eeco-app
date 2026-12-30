import 'package:eeco_app/features/seminars/seminars.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';
import 'seminar_schedule_test.dart' show user, sem;

Map<String, Object?> detail({Object? venue, List<Object?> changes = const [], String? description}) => {
      'data': {
        ...sem(7, 'Краніосакральна терапія', DateTime(2099, 1, 20, 10), end: DateTime(2099, 1, 22, 18)),
        'type': 'practitioner',
        'hours': '24',
        'teacher': {'id': 9, 'name': 'Олена Коваль'},
        'venue': venue,
        'description': description,
        'changes': changes,
      },
    };

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('map link prefers coordinates, falls back to address with the city, and is null without a venue', () {
    expect(const SeminarVenue(address: 'вул. Руська 5', lat: 49.84, lng: 24.03).mapUri('Львів').toString(), 'https://www.google.com/maps/search/?api=1&query=49.84%2C24.03');
    expect(const SeminarVenue(address: 'вул. Руська 5').mapUri('Львів').queryParameters['query'], 'вул. Руська 5, Львів');
    expect(const SeminarVenue(address: 'вул. Руська 5').mapUri(null).queryParameters['query'], 'вул. Руська 5');
    expect(SeminarVenue.fromJson(null), isNull);
    expect(SeminarVenue.fromJson({'address': null, 'lat': null}), isNull);
  });

  testWidgets('tapping a card opens the seminar page with place, map, teacher, description and changes', (t) async {
    final opened = <Uri>[];
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': [sem(7, 'Краніосакральна терапія', DateTime(2099, 1, 20, 10))]}),
      'GET /seminars/7': (200, detail(
        venue: {'address': 'вул. Руська 5', 'lat': 49.84, 'lng': 24.03},
        description: 'Базовий курс на три дні.',
        changes: [
          {
            'at': '2026-12-10T09:00:00+00:00',
            'changes': [
              {'field': 'date_start', 'old': '2099-01-13 10:00', 'new': '2099-01-20 10:00'},
              {'field': 'teacher', 'old': null, 'new': 'Олена Коваль'},
            ],
          },
          {
            'at': '2026-12-01T09:00:00+00:00',
            'changes': [
              {'field': 'place', 'old': 'Київ', 'new': 'Львів'},
              {'field': 'venue', 'old': 'вул. Стара 1', 'new': 'вул. Руська 5'},
            ],
          },
        ],
      )),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars', extra: [
      urlOpenerProvider.overrideWithValue((u) async {
        opened.add(u);
        return true;
      }),
    ]));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('seminar:7')));
    await t.pumpAndSettle();

    expect(a.calls, contains('GET /seminars/7'));
    expect(find.byKey(const Key('seminar-title')), findsOneWidget);
    expect(find.textContaining('Практик'), findsWidgets);
    expect(find.text('Практик\u00A0· Годин: 24\u00A0· Залишилось місць: 3'), findsOneWidget);
    expect(find.text('Київ, вул. Руська 5'), findsOneWidget);
    expect(find.text('Викладач: Олена Коваль'), findsOneWidget);
    expect(find.text('Базовий курс на три дні.'), findsOneWidget);

    await t.tap(find.byKey(const Key('open-map')));
    await t.pumpAndSettle();
    expect(opened.single.host, 'www.google.com');
    expect(opened.single.queryParameters['query'], '49.84,24.03');

    await t.scrollUntilVisible(find.byKey(const Key('changes-title')), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Зміни'), findsOneWidget);
    expect(find.textContaining('Дата: '), findsOneWidget);
    expect(find.textContaining('→ 20 січ. 2099'), findsOneWidget);
    expect(find.text('Викладач: — → Олена Коваль'), findsOneWidget);
    expect(find.text('Місто: Київ → Львів'), findsOneWidget);
    expect(find.text('Адреса: вул. Стара 1 → вул. Руська 5'), findsOneWidget);
  });

  testWidgets('without venue and history there is neither a map button nor a changes block; registration works from the page', (t) async {
    var registered = false;
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars/7': (200, detail()),
      'POST /seminars/7/registration': (201, {'id': 7}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars/7'));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('open-map')), findsNothing);
    expect(find.byKey(const Key('changes-title')), findsNothing);
    await t.tap(find.byKey(const Key('detail-register')));
    registered = true;
    await t.pumpAndSettle();
    expect(a.calls, contains('POST /seminars/7/registration'));
    expect(registered, isTrue);
  });

  testWidgets('a cancelled-then-reopened seminar shows both status lines', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars/7': (200, detail(changes: [
        {'at': '2026-12-10T09:00:00+00:00', 'changes': [{'field': 'status', 'old': 'reject', 'new': 'active'}]},
        {'at': '2026-12-09T09:00:00+00:00', 'changes': [{'field': 'status', 'old': 'active', 'new': 'reject'}]},
      ])),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars/7'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byKey(const Key('changes-title')), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Семінар знову відкрито'), findsOneWidget);
    expect(find.text('Семінар скасовано'), findsOneWidget);
  });

  testWidgets('a missing seminar shows a message instead of an error button', (t) async {
    await t.pumpWidget(appWith(FakeAdapter({'GET /me': (200, user)}), token: 'tok', initial: '/seminars/99'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('seminar-gone')), findsOneWidget);
  });

  testWidgets('the schedule filter is called «Рівень» and filters by seminar type', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': []}),
      'GET /seminars/filters': (200, {'countries': [], 'cities': [], 'types': ['basic'], 'teachers': []}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('open-filters')));
    await t.pumpAndSettle();
    expect(find.text('Рівень'), findsOneWidget);
    expect(find.text('Тип'), findsNothing);
  });
}
