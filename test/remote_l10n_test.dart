import 'package:eeco_app/core/remote_l10n.dart';
import 'package:eeco_app/core/texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  test('server strings override built-in ones; an added language falls back to English', () async {
    const overrides = TextOverrides({'cancel': 'Abbrechen', 'studyPlace': 'Ort: {place}'}, lang: 'de');
    final de = await const RemoteL10nDelegate(overrides).load(const Locale('de'));
    expect(de.cancel, 'Abbrechen');
    expect(de.studyPlace('Berlin'), 'Ort: Berlin');
    expect(de.language, 'Language');
    expect(de.localeName, 'de');
    // рядки іншої мови не застосовуються
    final uk = await const RemoteL10nDelegate(overrides).load(const Locale('uk'));
    expect(uk.cancel, isNot('Abbrechen'));
  });

  testWidgets('a language added on the server appears in the profile and is applied', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({'locale': 'de'});
    final a = FakeAdapter({
      'GET /me': (200, {'id': 1, 'first_name': 'А', 'last_name': 'Б', 'phone': '+380670000001', 'roles': ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /app/bootstrap': (200, {'languages': [{'code': 'de', 'name': 'Deutsch'}]}),
      'GET /texts?lang=de': (200, {'lang': 'de', 'strings': {'language': 'Sprache'}}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/profile'));
    await t.pumpAndSettle();
    expect(find.text('Sprache'), findsOneWidget);
    expect(find.text('Deutsch'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
