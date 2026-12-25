import 'package:eeco_app/core/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show user;
import 'helpers.dart';

void main() {
  test('шапка й акцент залежать від факультету: остеопатія синя, акупунктура зелена', () {
    expect(eecoTheme().appBarTheme.backgroundColor, EecoColors.blue);
    expect(eecoTheme(direction: 'osteopathy').appBarTheme.backgroundColor, EecoColors.blue);
    expect(eecoTheme(direction: 'acupuncture').appBarTheme.backgroundColor, EecoColors.greenText);
    expect(eecoTheme(direction: 'acupuncture').colorScheme.primary, EecoColors.greenText);
    expect(eecoTheme().colorScheme.primary, EecoColors.blue);
    // темна тема: акцент акупунктури світлий зелений, шапка лишається темно-зеленою
    expect(eecoDarkTheme(direction: 'acupuncture').appBarTheme.backgroundColor, EecoColors.greenText);
    expect(eecoDarkTheme(direction: 'acupuncture').colorScheme.primary, isNot(eecoDarkTheme().colorScheme.primary));
  });

  test('плитки розділів мають кольори брендбуку', () {
    expect(sectionTileColors('schedule')!.$1, EecoColors.blue);
    expect(sectionTileColors('library')!.$1, EecoColors.greenText);
    expect(sectionTileColors('study')!.$1, EecoColors.yellow);
    expect(sectionTileColors('study')!.$2, EecoColors.ink); // жовтий лише з темним значком
    expect(sectionTileColors('calculators'), isNull);
  });

  testWidgets('профіль: рівень і години показуються за справжніми даними', (t) async {
    SharedPreferences.setMockInitialValues({});
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /me/study': (200, {
        'level': 3,
        'items': [],
        'hours_total': 430,
        'card': {'hours': {'percent': 27, 'total_done': 430, 'categories': {}}},
        'program': {'norms': {'total': 1600}},
      }),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/profile'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('profile-level')), findsOneWidget);
    expect(find.byKey(const Key('profile-hours')), findsOneWidget);
    expect(find.byKey(const Key('logout')), findsOneWidget);
  });

  testWidgets('профіль: без рівня й норми годин плашки й картки немає', (t) async {
    SharedPreferences.setMockInitialValues({});
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /me/study': (200, {'level': 0, 'items': [], 'hours_total': 0, 'card': null, 'program': null}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/profile'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('profile-level')), findsNothing);
    expect(find.byKey(const Key('profile-hours')), findsNothing);
    expect(find.byKey(const Key('profile-photo')), findsOneWidget);
  });
}
