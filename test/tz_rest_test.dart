import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show user;
import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final routes = {
    'GET /me': (200, user),
    'GET /notifications/unread-count': (200, {'count': 0}),
    'GET /app/bootstrap': (200, {
      'home': {
        'tiles': [
          {'id': 'library', 'visible': true, 'icon': 'star', 'roles': <String>[]},
          {'id': 'calculators', 'visible': true, 'icon': null, 'roles': ['teacher']},
        ],
      },
    }),
    'GET /me/study': (200, {
      'level': 1,
      'hours_total': 8,
      'items': <dynamic>[],
      'card': {
        'city': 'Київ',
        'country': 'Україна',
        'hours': {'categories': <String, dynamic>{}, 'percent': 40, 'total_done': 8},
      },
      'program': {'name': 'Програма', 'norms': {'total': 20}},
      'plan': {
        'level': 2,
        'items': [
          {'type': 'basic', 'state': 'done'},
          {'type': 'practitioner', 'state': 'not_started'},
        ],
      },
    }),
  };

  testWidgets('home: cabinet card with progress, college subtitle, tile limited to a role is hidden', (t) async {
    await t.pumpWidget(appWith(FakeAdapter(Map.of(routes)), token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cabinet-card')), findsOneWidget);
    expect(find.byKey(const Key('cabinet-progress')), findsOneWidget);
    expect(find.byKey(const Key('college-subtitle')), findsOneWidget);
    expect(find.byKey(const Key('tile:/library')), findsOneWidget);
    expect(find.byIcon(Icons.star_outline), findsOneWidget);
    expect(find.byKey(const Key('tile:/calculators')), findsNothing);
  });

  testWidgets('study: place and the plan of the next level', (t) async {
    await t.pumpWidget(appWith(FakeAdapter(Map.of(routes)), token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('study-place')), findsOneWidget);
    expect(find.byKey(const Key('plan:basic')), findsOneWidget);
    expect(find.byKey(const Key('plan:practitioner')), findsOneWidget);
  });

  testWidgets('study: the plan lists every level of the program, not only the next one', (t) async {
    final r = <String, (int, Object?)>{...routes};
    final study = Map<String, dynamic>.from(routes['GET /me/study']!.$2 as Map);
    study['plan'] = {
      'level': 3,
      'items': [
        {'type': null, 'title': 'Семінар В', 'state': 'not_started'},
      ],
      'levels': [
        {
          'level': 2,
          'level_display': 1,
          'current': true,
          'items': [
            {'type': null, 'title': 'Семінар А', 'state': 'done'},
            {'type': null, 'title': 'Семінар Б', 'state': 'not_started'},
          ],
        },
        {
          'level': 3,
          'level_display': 2,
          'current': false,
          'items': [
            {'type': null, 'title': 'Семінар В', 'state': 'not_started'},
          ],
        },
      ],
    };
    r['GET /me/study'] = (200, study);
    await t.pumpWidget(appWith(FakeAdapter(r), token: 'tok', initial: '/study'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('plan:2:Семінар А')), findsOneWidget);
    expect(find.byKey(const Key('plan:2:Семінар Б')), findsOneWidget);
    expect(find.byKey(const Key('plan:3:Семінар В')), findsOneWidget);
  });
}
