import 'package:eeco_app/core/bootstrap.dart';
import 'package:eeco_app/core/directions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

const _sections = [
  {'id': 'atlas', 'kind': 'atlas_maps'},
  {'id': 'techniques', 'kind': 'library', 'category': 'osteo_techniques'},
  {'id': 'tests', 'kind': 'quizzes'},
];

Map<String, (int, Object?)> routes({bool enabled = true, List<String>? directions}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'С', 'last_name': 'Т', 'phone': '+380670000001', 'roles': ['student'], 'directions': ?directions}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /app/bootstrap': (200, {
        'modules': {'directions': enabled},
        'directions': {'enabled': enabled, 'codes': ['osteopathy', 'acupuncture'], 'sections': {'osteopathy': _sections}},
        'home': {'tiles': [], 'blocks': []},
      }),
      'GET /library/categories?lang=uk': (200, {'data': []}),
      'GET /library/materials?category=osteo_techniques&lang=uk': (200, {'data': []}),
    };

void main() {
  setUp(() => hiddenDirections = {}); // тут перевіряється розмежування доступу, а не приховування (див. director_answers_test)

  test('bootstrap parses direction flags and sections', () {
    final b = Bootstrap.fromJson({'directions': {'enabled': true, 'sections': {'osteopathy': _sections}}});
    expect(b.directionsEnabled, isTrue);
    expect(b.directionSections['osteopathy']!.map((s) => s['id']), ['atlas', 'techniques', 'tests']);
    expect(Bootstrap.fromJson({}).directionsEnabled, isFalse);
  });

  testWidgets('direction choice lists only directions the server allows', (t) async {
    phone(t);
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(appWith(FakeAdapter(routes(directions: ['acupuncture'])), token: 'tok', initial: '/directions'));
    await t.pumpAndSettle();
    // єдиний дозволений напрям обирається сам, екран вибору не показується
    expect(find.byKey(const Key('direction:osteopathy')), findsNothing);
    expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
  });

  testWidgets('no allowed directions shows a message', (t) async {
    phone(t);
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(appWith(FakeAdapter(routes(directions: [])), token: 'tok', initial: '/directions'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('directions-none')), findsOneWidget);
    expect(find.byKey(const Key('direction:osteopathy')), findsNothing);
  });

  testWidgets('flag off: both directions stay available, old behaviour', (t) async {
    phone(t);
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(appWith(FakeAdapter(routes(enabled: false, directions: ['acupuncture'])), token: 'tok', initial: '/directions'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('direction:osteopathy')), findsOneWidget);
    expect(find.byKey(const Key('direction:acupuncture')), findsOneWidget);
  });

  testWidgets('osteopathy home has its section tile instead of the point atlas, and the section opens the library category', (t) async {
    phone(t);
    SharedPreferences.setMockInitialValues({'direction': 'osteopathy'});
    await t.pumpWidget(appWith(FakeAdapter(routes(directions: ['osteopathy'])), token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/osteopathy')), findsOneWidget);
    expect(find.byKey(const Key('tile:/atlas')), findsNothing);

    await t.tap(find.byKey(const Key('tile:/osteopathy')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('osteo:atlas')), findsOneWidget);
    expect(find.byKey(const Key('osteo:tests')), findsOneWidget);
    expect(find.byKey(const Key('osteo:indications')), findsNothing); // склад розділів задає сервер
    await t.tap(find.byKey(const Key('osteo:techniques')));
    await t.pumpAndSettle();
    expect(find.text('Остеопатичні техніки'), findsWidgets);
  });

  testWidgets('flag off: osteopathy home keeps the point atlas and has no section tile', (t) async {
    phone(t);
    SharedPreferences.setMockInitialValues({'direction': 'osteopathy'});
    await t.pumpWidget(appWith(FakeAdapter(routes(enabled: false)), token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/atlas')), findsOneWidget);
    expect(find.byKey(const Key('tile:/osteopathy')), findsNothing);
  });

  testWidgets('calculators are hidden in osteopathy and kept in acupuncture', (t) async {
    phone(t);
    SharedPreferences.setMockInitialValues({'direction': 'osteopathy'});
    await t.pumpWidget(appWith(FakeAdapter(routes()), token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/osteopathy')), findsOneWidget);
    expect(find.byKey(const Key('tile:/calculators')), findsNothing);
    expect(find.byKey(const Key('tile:/calculators/bioclock')), findsNothing);
    expect(directionByCode('acupuncture')!.features, contains('calculators'));
  });

  testWidgets('chosen direction that is no longer allowed sends the user back to the choice', (t) async {
    phone(t);
    SharedPreferences.setMockInitialValues({'direction': 'osteopathy'});
    await t.pumpWidget(appWith(FakeAdapter(routes(directions: ['acupuncture'])), token: 'tok'));
    await t.pumpAndSettle();
    // повертає на вибір, але лишився один дозволений напрям: він обирається сам
    expect(find.byKey(const Key('direction:osteopathy')), findsNothing);
    expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
  });
}
