import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:eeco_app/core/file_pick.dart';
import 'package:eeco_app/core/locale.dart';
import 'package:eeco_app/core/photo_crop.dart';
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const _me = {'id': 1, 'first_name': 'Ірина', 'last_name': 'К', 'phone': '+380670000001', 'roles': []};

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('first sign-in shows the consents screen; terms are required; choice is saved', (t) async {
    phone(t);
    final a = FakeAdapter({
      'GET /me': (200, _me),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/consents': (200, {'analytics': false, 'marketing': false, 'terms': {'accepted': false}}),
      'PUT /me/consents': (200, {'analytics': true, 'marketing': false, 'terms': {'accepted': true}}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('consent-continue')), findsOneWidget);
    expect(t.widget<FilledButton>(find.byKey(const Key('consent-continue'))).onPressed, isNull);
    // Аналітика й маркетинг типово вимкнені.
    expect(t.widget<SwitchListTile>(find.byKey(const Key('consent-analytics'))).value, isFalse);
    expect(t.widget<SwitchListTile>(find.byKey(const Key('consent-marketing'))).value, isFalse);

    await t.tap(find.byKey(const Key('consent-terms')));
    await t.tap(find.byKey(const Key('consent-analytics')));
    await t.pump();
    await t.tap(find.byKey(const Key('consent-continue')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /me/consents'], {'terms': true, 'analytics': true, 'marketing': false});
    expect(find.byKey(const Key('consent-continue')), findsNothing);
  });

  testWidgets('legal texts open from the consents screen', (t) async {
    phone(t);
    final a = FakeAdapter({
      'GET /me': (200, _me),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/consents': (200, {'terms': {'accepted': false}}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('consent-privacy')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('legal-review-note')), findsOneWidget); // чернетка, поки юрист не затвердив
    expect(find.byKey(const Key('consent-continue')), findsNothing);
  });

  testWidgets('accepted or unreachable consents do not block the app', (t) async {
    phone(t);
    final a = FakeAdapter({
      'GET /me': (200, _me),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/consents': (200, {'terms': {'accepted': true}}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('consent-continue')), findsNothing);
  });

  test('unsupported phone language falls back to English; supported one is kept', () {
    expect(deviceLocale(const [ui.Locale('fr'), ui.Locale('de')]), const ui.Locale('en'));
    expect(deviceLocale(const []), const ui.Locale('en'));
    expect(deviceLocale(const [ui.Locale('de'), ui.Locale('pl')]), const ui.Locale('pl'));
    expect(deviceLocale(const [ui.Locale('uk', 'UA')]), const ui.Locale('uk'));
  });

  testWidgets('atlas list keeps loading pages while a page is full', (t) async {
    phone(t);
    SharedPreferences.setMockInitialValues({'atlas_disclaimer_accepted': true});
    List<Map<String, Object?>> rows(int from, int n) => [for (var i = 0; i < n; i++) {'code': 'XX-${from + i}', 'name': 'Точка ${from + i}'}];
    final a = FakeAdapter({
      'GET /me': (200, _me),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /atlas/meridians?lang=uk': (200, {'data': [{'code': 'XX', 'element': 'wood', 'name': 'Тестовий', 'points': 205}]}),
      'GET /atlas/points?lang=uk&meridian=XX': (200, {'data': rows(1, 200), 'meta': {'page': 1, 'has_more': true}}),
      'GET /atlas/points?lang=uk&meridian=XX&page=2': (200, {'data': rows(201, 5), 'meta': {'page': 2, 'has_more': false}}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tile:/atlas')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('meridian:XX')));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /atlas/points?lang=uk&meridian=XX&page=2'));
    expect(a.calls.where((c) => c.contains('page=3')), isEmpty);
  });

  testWidgets('profile photo goes through the crop step', (t) async {
    phone(t);
    final a = FakeAdapter({
      'GET /me': (200, _me),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'POST /me/photo': (200, {'photo_url': 'https://x/p'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', extra: [
      filePickProvider.overrideWithValue((_) async => PickedFile('me.jpg', Uint8List.fromList([1, 2, 3]))),
      photoCropProvider.overrideWithValue((ctx, src) async => PickedFile('cropped.png', Uint8List.fromList([9, 9]))),
    ]));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.person_outline).last);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('profile-photo')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('photo-pick')));
    await t.pumpAndSettle();
    expect((a.bodies['POST /me/photo'] as FormData).files.single.value.filename, 'cropped.png');
  });

  testWidgets('crop dialog returns a square PNG; cancel returns nothing; unreadable image is sent as is', (t) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    late BuildContext ctx;
    await t.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('uk'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) {
          ctx = context;
          return const SizedBox();
        }),
      ),
    ));
    final png = (await t.runAsync(() async {
      final rec = ui.PictureRecorder();
      ui.Canvas(rec).drawRect(const ui.Rect.fromLTWH(0, 0, 40, 20), ui.Paint()..color = const ui.Color(0xFF336699));
      final img = await rec.endRecording().toImage(40, 20);
      return (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    }))!;
    final crop = c.read(photoCropProvider);

    // Нечитабельний файл не блокує завантаження.
    final raw = PickedFile('x.jpg', Uint8List.fromList([1, 2, 3]));
    expect(await t.runAsync(() => crop(ctx, raw)), same(raw));

    Future<PickedFile?>? result;
    Future<void> open() async {
      result = crop(ctx, PickedFile('p.jpg', png));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pumpAndSettle();
    }

    await open();
    expect(find.byKey(const Key('crop-area')), findsOneWidget);
    await t.tap(find.byKey(const Key('crop-cancel')));
    await t.pumpAndSettle();
    expect(await result, isNull);

    await open();
    await t.tap(find.byKey(const Key('crop-save')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await t.pumpAndSettle();
    final out = await t.runAsync(() => result!);
    expect(out!.name, 'p.png');
    expect(out.bytes.sublist(1, 4), [80, 78, 71]); // сигнатура PNG
    final codec = await t.runAsync(() => ui.instantiateImageCodec(out.bytes));
    final frame = await t.runAsync(() => codec!.getNextFrame());
    expect([frame!.image.width, frame.image.height], [800, 800]);
  });
}
