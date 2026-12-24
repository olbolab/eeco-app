import 'package:eeco_app/features/seminars/seminar_filters.dart';
import 'package:eeco_app/features/seminars/seminars.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

Map<String, Object?> sem(int id, String title, DateTime start, {DateTime? end}) => {
      'id': id,
      'title': title,
      'starts_at': start.toIso8601String(),
      'ends_at': (end ?? start).toIso8601String(),
      'city': 'Київ',
      'seats_left': 3,
      'my_registration': null,
    };

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('filters build a query only from chosen values', () {
    expect(seminarsPath(const SeminarFilters().toQuery()), '/seminars');
    const f = SeminarFilters(country: 1, city: 4, type: 'basic', teacher: 9, mine: true);
    expect(f.activeCount, 5);
    expect(seminarsPath(f.toQuery()), '/seminars?country=1&region=4&type=basic&teacher=9&mine=1');
  });

  testWidgets('filter sheet narrows the list through the API', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': [sem(7, 'Усі семінари', DateTime(2099, 1, 20, 10))]}),
      'GET /seminars?country=1': (200, {'data': [sem(8, 'Тільки Україна', DateTime(2099, 1, 21, 10))]}),
      'GET /seminars/filters': (200, {
        'countries': [{'id': 1, 'name': 'Україна'}, {'id': 2, 'name': 'Польща'}],
        'cities': [{'id': 4, 'name': 'Київ', 'country_id': 1}],
        'types': ['basic'],
        'teachers': [{'id': 9, 'name': 'Олена'}],
      }),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars'));
    await t.pumpAndSettle();
    expect(find.text('Усі семінари'), findsOneWidget);

    await t.tap(find.byKey(const Key('open-filters')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('filter-country:all')));
    await t.tap(find.byKey(const Key('filter-country:all')));
    await t.pumpAndSettle();
    await t.tap(find.text('Україна').last);
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('filters-apply')));
    await t.tap(find.byKey(const Key('filters-apply')));
    await t.pumpAndSettle();

    expect(a.calls, contains('GET /seminars?country=1'));
    expect(find.text('Тільки Україна'), findsOneWidget);
    expect(find.text('Усі семінари'), findsNothing);

    // Скидання повертає повний список
    await t.tap(find.byKey(const Key('open-filters')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('filters-reset')));
    await t.tap(find.byKey(const Key('filters-reset')));
    await t.pumpAndSettle();
    expect(find.text('Усі семінари'), findsOneWidget);
  });

  testWidgets('month view marks days with seminars and lists the chosen day', (t) async {
    final now = DateTime.now();
    final m = DateTime(now.year, now.month);
    final next = DateTime(now.year, now.month + 1);
    String d(DateTime x) => DateFormat('yyyy-MM-dd').format(x);
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': <Object>[]}),
      // триденний семінар 10–12 числа поточного місяця
      'GET /seminars?from=${d(m)}&to=${d(next)}': (200, {'data': [sem(5, 'Триденний', DateTime(m.year, m.month, 10, 10), end: DateTime(m.year, m.month, 12, 17))]}),
      'GET /seminars?from=${d(next)}&to=${d(DateTime(now.year, now.month + 2))}': (200, {'data': <Object>[]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('view:month')));
    await t.pumpAndSettle();

    for (final day in [10, 11, 12]) {
      expect(find.byKey(Key('dot:$day')), findsOneWidget, reason: 'день $day');
    }
    expect(find.byKey(const Key('dot:13')), findsNothing);

    await t.tap(find.byKey(const Key('day:11')));
    await t.pumpAndSettle();
    expect(find.text('Триденний'), findsOneWidget);
    await t.tap(find.byKey(const Key('day:20')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('no-seminars-day')), findsOneWidget);

    await t.tap(find.byKey(const Key('month-next')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('dot:11')), findsNothing);
    expect(a.calls, contains('GET /seminars?from=${d(next)}&to=${d(DateTime(now.year, now.month + 2))}'));
  });

  testWidgets('month view opens on the month of the nearest seminar when this month is empty', (t) async {
    final now = DateTime.now();
    final m = DateTime(now.year, now.month);
    final target = DateTime(now.year, now.month + 3);
    String d(DateTime x) => DateFormat('yyyy-MM-dd').format(x);
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': [sem(7, 'Далекий', DateTime(target.year, target.month, 15, 10))]}),
      'GET /seminars?from=${d(m)}&to=${d(DateTime(m.year, m.month + 1))}': (200, {'data': <Object>[]}),
      'GET /seminars?from=${d(target)}&to=${d(DateTime(target.year, target.month + 1))}': (200, {'data': [sem(7, 'Далекий', DateTime(target.year, target.month, 15, 10))]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('view:month')));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('dot:15')), findsOneWidget);
    expect(a.calls, contains('GET /seminars?from=${d(target)}&to=${d(DateTime(target.year, target.month + 1))}'));
  });

  testWidgets('add to calendar opens the signed link, and tells the user when it fails', (t) async {
    final opened = <Uri>[];
    var allow = true;
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /seminars': (200, {'data': [sem(7, 'Семінар', DateTime(2099, 1, 20, 10))]}),
      'GET /seminars/7/calendar-link': (200, {'url': 'https://api.example/seminars/7/calendar.ics?signature=abc'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/seminars', extra: [
      urlOpenerProvider.overrideWithValue((u) async {
        opened.add(u);
        return allow;
      }),
    ]));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('calendar:7')));
    await t.pumpAndSettle();
    expect(opened.single.path, '/seminars/7/calendar.ics');
    expect(find.text('Не вдалося відкрити календар. Спробуйте ще раз.'), findsNothing);

    allow = false;
    await t.tap(find.byKey(const Key('calendar:7')));
    await t.pumpAndSettle();
    expect(find.text('Не вдалося відкрити календар. Спробуйте ще раз.'), findsOneWidget);
  });
}
