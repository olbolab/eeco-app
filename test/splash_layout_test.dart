import 'package:eeco_app/features/splash/splash_screen.dart';
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash is centered on the full width', (t) async {
    t.view.physicalSize = const Size(3000, 2400);
    t.view.devicePixelRatio = 3;
    await t.pumpWidget(const ProviderScope(child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: SplashScreen(autoAfter: null))));
    await t.pump();
    // Колонка має займати всю ширину екрана, інакше на вузькому тексті все з'їжджає вліво.
    expect(t.getSize(find.descendant(of: find.byKey(const Key('splash')), matching: find.byType(Column))).width, 1000);
  });
}
