import 'package:eeco_app/core/web_test.dart';
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget w, {String lang = 'uk'}) => MaterialApp(locale: Locale(lang), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: w));

void main() {
  testWidgets('web test banner is shown above the app when enabled', (t) async {
    await t.pumpWidget(_app(const WebTestBanner(enabled: true, child: Text('app body'))));
    expect(find.byKey(const Key('web-test-banner')), findsOneWidget);
    expect(find.text('app body'), findsOneWidget);
    expect(find.textContaining('Тестова веб-версія'), findsOneWidget);
  });

  testWidgets('banner text follows the language, English for the rest', (t) async {
    await t.pumpWidget(_app(const WebTestBanner(enabled: true, child: SizedBox()), lang: 'pl'));
    expect(find.textContaining('Test web version'), findsOneWidget);
  });

  testWidgets('store builds (no WEB_TEST) never show the banner', (t) async {
    await t.pumpWidget(_app(const WebTestBanner(child: Text('app body'))));
    expect(find.byKey(const Key('web-test-banner')), findsNothing);
    expect(find.text('app body'), findsOneWidget);
  });
}
