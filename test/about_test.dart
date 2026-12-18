import 'dart:io';

import 'package:eeco_app/core/bootstrap.dart' show appVersionProvider;
import 'package:eeco_app/core/mini_markdown.dart';
import 'package:eeco_app/features/profile/about_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

void main() {
  test('legal asset: six languages, English for any other', () {
    expect(legalAsset('privacy', 'uk'), 'assets/legal/privacy-uk.md');
    expect(legalAsset('terms', 'bg'), 'assets/legal/terms-bg.md');
    expect(legalAsset('privacy', 'cs'), 'assets/legal/privacy-cs.md');
    expect(legalAsset('terms', 'pl'), 'assets/legal/terms-pl.md');
    expect(legalAsset('privacy', 'de'), 'assets/legal/privacy-en.md');
  });

  testWidgets('mini markdown: headings, bold, bullets and tables', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: MiniMarkdown('# Заголовок\n\n## 1. Розділ\nЗвичайний **жирний** текст.\n\n- перший\n- другий\n\n| Дані | Навіщо |\n|---|---|\n| Телефон | вхід |\n')))));
    expect(find.text('Заголовок'), findsOneWidget);
    expect(find.text('1. Розділ'), findsOneWidget);
    expect(find.textContaining('жирний', findRichText: true), findsOneWidget);
    expect(find.textContaining('перший', findRichText: true), findsOneWidget);
    expect(find.textContaining('Телефон', findRichText: true), findsOneWidget);
    expect(find.textContaining('Навіщо:', findRichText: true), findsOneWidget); // назва стовпця біля значення
    expect(find.text('---'), findsNothing); // роздільник таблиці не показується
  });

  testWidgets('about: version, privacy and terms open from the profile, review note shown', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = FakeAdapter({'GET /me': (200, user), 'GET /notifications/unread-count': (200, {'count': 0})});
    await t.pumpWidget(appWith(a, token: 'tok', extra: [appVersionProvider.overrideWith((_) async => '1.2.3')]));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.person_outline).last);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byKey(const Key('about')), 100);
    await t.tap(find.byKey(const Key('about')));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('about-version')), findsOneWidget);
    expect(find.textContaining('1.2.3'), findsOneWidget);

    await t.tap(find.byKey(const Key('about-privacy')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('legal-review-note')), findsOneWidget);
    expect(find.textContaining('Політика конфіденційності EECO Academy', findRichText: true), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('about-terms')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('legal-review-note')), findsOneWidget);
    expect(find.textContaining('Умови користування застосунком EECO Academy', findRichText: true), findsOneWidget);
  });

  test('privacy texts mention the profile photo and the 24-month action log in every language', () {
    for (final l in legalLanguages) {
      final s = File('assets/legal/privacy-$l.md').readAsStringSync();
      expect(s, contains('24'), reason: l);
      expect(RegExp(r'фото профіл|фото профил|profile photo|профилна снимка|profilov(á|a) fotografi|zdj(ę|e)cie profilowe', caseSensitive: false).hasMatch(s), isTrue, reason: l);
    }
  });
}
