import 'package:eeco_app/core/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
}

const _me = {'id': 1, 'first_name': 'Ірина', 'last_name': 'К', 'phone': '+380670000001', 'roles': []};

void main() {
  test('dark theme keeps brand roles and AA contrast', () {
    final d = eecoDarkTheme();
    final s = d.colorScheme;
    expect(s.brightness, Brightness.dark);
    expect(d.extension<ElementColors>(), isNotNull); // п'ять елементів не залежать від теми
    for (final (fg, bg, min) in [
      (s.onSurface, d.scaffoldBackgroundColor, 7.0),
      (s.onSurface, s.surface, 7.0),
      (s.onSurfaceVariant, s.surface, 4.5),
      (s.onPrimary, s.primary, 4.5),
      (s.primary, s.surface, 4.5),
      (s.primary, s.primaryContainer, 4.5),
      (s.secondary, s.surface, 4.5),
      (s.error, s.surface, 4.5),
      (s.onTertiary, s.tertiary, 4.5),
      (s.onInverseSurface, s.inverseSurface, 4.5),
      (s.outline, s.surface, 3.0),
    ]) {
      expect(_contrast(fg, bg), greaterThanOrEqualTo(min), reason: '$fg on $bg');
    }
    // шапка лишається фірмового синього в обох темах
    expect(d.appBarTheme.backgroundColor, EecoColors.blue);
    expect(eecoTheme().appBarTheme.backgroundColor, EecoColors.blue);
  });

  test('the dark element (Water) gets a light outline only on dark backgrounds', () {
    const water = ElementColors.standard;
    expect(ElementColors.edgeFor(water.water), isNull);
    expect(ElementColors.edgeFor(water.water, Brightness.dark), isNotNull);
    expect(ElementColors.edgeFor(water.wood, Brightness.dark), isNull);
  });

  testWidgets('profile switches theme and remembers it', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = FakeAdapter({'GET /me': (200, _me), 'GET /notifications/unread-count': (200, {'count': 0})});
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.person_outline).last);
    await t.pumpAndSettle();
    expect(Theme.of(t.element(find.byKey(const Key('theme-mode')))).brightness, Brightness.light);
    await t.tap(find.descendant(of: find.byKey(const Key('theme-mode')), matching: find.byType(DropdownButton<ThemeMode>)));
    await t.pumpAndSettle();
    await t.tap(find.text('Темна').last);
    await t.pumpAndSettle();
    expect(Theme.of(t.element(find.byKey(const Key('theme-mode')))).brightness, Brightness.dark);
    expect((await SharedPreferences.getInstance()).getString('theme_mode'), 'dark');
  });
}
