import 'package:eeco_app/core/bootstrap.dart';
import 'package:eeco_app/core/reduce_motion.dart';
import 'package:eeco_app/core/skeleton.dart';
import 'package:eeco_app/features/library/library_screen.dart' show DriftingWatermark, WatermarkPainter;
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bootstrap_news_test.dart' show boot, api;
import 'helpers.dart';

Widget _host(Widget child, {bool reduceMotion = false}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uk'),
      home: MediaQuery(data: MediaQueryData(disableAnimations: reduceMotion), child: Scaffold(body: child)),
    );

Offset _shift(WidgetTester t) => ((t.widget<CustomPaint>(find.byKey(const Key('watermark'))).painter) as WatermarkPainter).shift;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'direction': 'osteopathy'}));

  group('рухомий водяний знак', () {
    testWidgets('повільно зміщується з часом', (t) async {
      await t.pumpWidget(_host(const DriftingWatermark(text: 'Олена П · #1', opacity: 0.12)));
      expect(_shift(t), Offset.zero);
      await t.pump(const Duration(seconds: 3));
      final s1 = _shift(t);
      expect(s1.dx, greaterThan(0));
      await t.pump(const Duration(seconds: 3));
      expect(_shift(t).dx, greaterThan(s1.dx));
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('у режимі «зменшити рух» стоїть на місці', (t) async {
      await t.pumpWidget(_host(const DriftingWatermark(text: 'Олена П · #1', opacity: 0.12), reduceMotion: true));
      await t.pump(const Duration(seconds: 5));
      expect(_shift(t), Offset.zero);
      expect(find.byKey(const Key('watermark')), findsOneWidget, reason: 'знак лишається на екрані');
    });
  });

  group('скелети завантаження', () {
    testWidgets('мерехтять і мають підпис для читача екрана', (t) async {
      await t.pumpWidget(_host(const SkeletonList()));
      expect(find.byKey(const Key('skeleton-list')), findsOneWidget);
      expect(find.bySemanticsLabel('Завантаження…'), findsOneWidget);
      expect(t.binding.hasScheduledFrame, isTrue, reason: 'мерехтіння триває');
    });

    testWidgets('у режимі «зменшити рух» не анімуються', (t) async {
      await t.pumpWidget(_host(const SkeletonList(), reduceMotion: true));
      await t.pump();
      expect(find.byKey(const Key('skeleton-list')), findsOneWidget);
      expect(t.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('перехід між екранами без ковзання, коли рух зменшено', (t) async {
      late ThemeData inner;
      await t.pumpWidget(_host(ReduceMotion(child: Builder(builder: (c) {
        inner = Theme.of(c);
        return const SizedBox();
      })), reduceMotion: true));
      expect(inner.pageTransitionsTheme.builders[TargetPlatform.android].runtimeType.toString(), '_NoTransitions');
      await t.pumpWidget(_host(ReduceMotion(child: Builder(builder: (c) {
        inner = Theme.of(c);
        return const SizedBox();
      }))));
      expect(inner.pageTransitionsTheme.builders[TargetPlatform.android].runtimeType.toString(), isNot('_NoTransitions'));
    });
  });

  group('банери головного екрана', () {
    test('розбір: порожні відкидаються, мова з запасною українською', () {
      final b = Bootstrap.fromJson({
        'home': {'banners': [
          {'id': 'a1', 'style': 'warning', 'text': {'uk': 'Технічні роботи', 'en': 'Maintenance', 'ru': ''}, 'route': 'news', 'roles': <String>[]},
          {'id': 'a2', 'text': <String, String>{}},
        ]},
      });
      expect(b.banners, hasLength(1));
      expect(b.banners.single.textFor('en'), 'Maintenance');
      expect(b.banners.single.textFor('pl'), 'Технічні роботи');
      expect(b.banners.single.style, 'warning');
    });

    testWidgets('банер видно на головній, натискання веде в розділ; для іншої ролі не видно', (t) async {
      final b = boot();
      (b['home'] as Map)['banners'] = [
        {'id': 'b1', 'style': 'info', 'text': {'uk': 'Запис на весняні семінари відкрито'}, 'route': 'schedule', 'roles': <String>[]},
        {'id': 'b2', 'style': 'success', 'text': {'uk': 'Лише для викладачів'}, 'route': null, 'roles': ['teacher']},
      ];
      final a = api(b, {'GET /seminars': (200, {'data': <Object>[]})});
      await t.pumpWidget(appWith(a, token: 'tok', initial: '/home'));
      await t.pumpAndSettle();
      expect(find.text('Запис на весняні семінари відкрито'), findsOneWidget);
      expect(find.text('Лише для викладачів'), findsNothing);

      await t.tap(find.byKey(const Key('banner:b1')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('banner:b1')), findsNothing, reason: 'перейшли в розклад');
    });

    testWidgets('без банерів головна виглядає як раніше', (t) async {
      await t.pumpWidget(appWith(api(boot()), token: 'tok', initial: '/home'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
      expect(find.byIcon(Icons.campaign_outlined), findsNothing);
    });
  });
}
