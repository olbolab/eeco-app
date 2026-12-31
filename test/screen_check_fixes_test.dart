import 'dart:typed_data';
import 'helpers.dart';
import 'package:eeco_app/core/api.dart';
import 'package:eeco_app/core/file_pick.dart';
import 'package:eeco_app/core/retry_view.dart';
import 'package:eeco_app/features/library/library_screen.dart' show pdfViewBuilderProvider;
import 'package:eeco_app/features/seminars/seminars.dart';
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget w) => ProviderScope(
      child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: w)),
    );

void main() {
  test('no network: two quick retries, then give up (no 40-second spinner)', () {
    final net = ApiException(0, 'network');
    expect(apiRetry(0, net), isNotNull);
    expect(apiRetry(1, net), isNotNull);
    expect(apiRetry(2, net), isNull);
    expect(apiRetry(0, ApiException(404, 'http_404')), isNull);
    expect(apiRetry(3, ApiException(500, 'http_500')), isNull);
  });

  testWidgets('RetryView explains a network failure and offers Retry', (t) async {
    var taps = 0;
    await t.pumpWidget(_app(RetryView(error: ApiException(0, 'network'), onRetry: () => taps++)));
    expect(find.byKey(const Key('retry-message')), findsOneWidget);
    expect(find.textContaining("Немає з'єднання"), findsOneWidget);
    await t.tap(find.text('Повторити'));
    expect(taps, 1);
  });

  testWidgets('RetryView says a record is gone on 404 and has no Retry', (t) async {
    await t.pumpWidget(_app(RetryView(error: ApiException(404, 'http_404'), onRetry: () {})));
    expect(find.text('Цей запис недоступний або видалений'), findsOneWidget);
    expect(find.text('Повторити'), findsNothing);
  });

  for (final lang in ['uk', 'bg', 'cs', 'pl', 'ru']) {
    testWidgets('seminar card on a 320 px phone keeps title and action readable ($lang)', (t) async {
      t.view.physicalSize = const Size(320 * 2, 568 * 2);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final s = Seminar(id: 7, title: 'Остеопатична практика, рівень 2', startsAt: DateTime(2027, 3, 14, 10), city: 'Київ', seatsLeft: 4, myRegistration: 'x', registrationStatus: 'confirmed', canCancel: true);
      t.platformDispatcher.localesTestValue = [Locale(lang)];
      addTearDown(() => t.platformDispatcher.localesTestValue = const [Locale('uk')]);
      await t.pumpWidget(_app(ListView(children: [SeminarCard(s)])));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      // Назва займає майже всю ширину картки, а не стовпчик з кількох літер.
      expect(t.getSize(find.text('Остеопатична практика, рівень 2')).width, greaterThan(200));
      expect(find.byKey(const Key('cancel:7')), findsOneWidget);
    });
  }

  testWidgets('a certificate that does not exist explains it instead of a bare Retry', (t) async {
    final a = FakeAdapter({'GET /me/certificates/999/pdf': (404, {'code': 'not_found'})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/certificate/999'));
    await t.pumpAndSettle();
    expect(find.text('Цей запис недоступний або видалений'), findsOneWidget);
    expect(find.text('Повторити'), findsNothing);
  });

  testWidgets('a student can save their own certificate PDF to the device', (t) async {
    final a = FakeAdapter({})..raw['GET /me/certificates/5/pdf'] = [37, 80, 68, 70];
    final saved = <(String, Uint8List, String)>[];
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/certificate/5', extra: [
      pdfViewBuilderProvider.overrideWithValue((bytes, name) => const SizedBox()),
      fileSaveProvider.overrideWithValue((name, bytes, mime) async {
        saved.add((name, bytes, mime));
        return true;
      }),
    ]));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('certificate:save')));
    await t.pumpAndSettle();
    expect(saved, hasLength(1));
    expect(saved.single.$1, 'certificate-5.pdf');
    expect(saved.single.$2, [37, 80, 68, 70]);
    expect(saved.single.$3, 'application/pdf');
    expect(find.text('Сертифікат збережено'), findsOneWidget);
  });

  testWidgets('no save button while the certificate is missing', (t) async {
    final a = FakeAdapter({'GET /me/certificates/999/pdf': (404, {'code': 'not_found'})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/certificate/999'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('certificate:save')), findsNothing);
  });
}
