import 'package:eeco_app/core/screen_protector.dart';
import 'package:eeco_app/features/library/library_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

/// Закрывающий запрос `closed` уходит из dispose — даём ему завершиться до конца теста.
Future<void> unmount(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
}

void main() {
  videoTests();
  late FakeAdapter a;
  late FakeProtector p;

  Future<void> openPdf(WidgetTester t) async {
    a = FakeAdapter({
      'GET /me': (200, user),
      'GET /library/materials': (200, {'data': [{'id': 5, 'title': 'Конспект', 'type': 'pdf', 'locked': false}, {'id': 6, 'title': 'Закрито', 'type': 'pdf', 'locked': true, 'lock_reason': 'material.level_required', 'lock_meta': {'required_level': 2}}]}),
      'POST /library/materials/5/access': (200, {'url': 'http://x/file/5', 'watermark': {'text': 'Олена П · #1', 'opacity': 0.12}}),
      'POST /library/materials/5/events': (204, null),
    });
    a.raw['GET http://x/file/5'] = [37, 80, 68, 70];
    p = FakeProtector();
    await t.pumpWidget(appWith(a, token: 'tok', extra: [
      screenProtectorProvider.overrideWithValue(p),
      pdfViewBuilderProvider.overrideWithValue((bytes, name) => Text('PDF:${bytes.length}:$name', key: const Key('pdf'))),
    ]));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.menu_book).last);
    await t.pumpAndSettle();
  }

  testWidgets('locked material is not openable and shows required level', (t) async {
    await openPdf(t);
    expect(find.text('Доступно з рівня 2 (Практик)'), findsOneWidget);
  });

  testWidgets('opening a pdf protects the screen, shows watermark, closing releases it', (t) async {
    await openPdf(t);
    await t.tap(find.text('Конспект'));
    await t.pumpAndSettle();
    expect(p.enabled, 1);
    expect(find.byKey(const Key('pdf')), findsOneWidget);
    expect(find.text('PDF:4:material-5.pdf'), findsOneWidget);
    expect(find.byKey(const Key('watermark')), findsOneWidget);

    t.state<NavigatorState>(find.byType(Navigator).last).pop();
    await t.pumpAndSettle();
    expect(p.disabled, 1);
    await unmount(t);
    expect(a.bodies['POST /library/materials/5/events'], {'action': 'closed'});
  });

  testWidgets('screen capture hides the content and is reported to the server', (t) async {
    await openPdf(t);
    await t.tap(find.text('Конспект'));
    await t.pumpAndSettle();

    p.ctrl.add(CaptureEvent.captureStarted);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('pdf')), findsNothing);
    expect(find.text('Вміст приховано, поки триває запис екрана.'), findsOneWidget);
    expect(a.bodies['POST /library/materials/5/events'], {'action': 'capture_detected'});

    p.ctrl.add(CaptureEvent.captureStopped);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('pdf')), findsOneWidget);

    p.ctrl.add(CaptureEvent.screenshot);
    await t.pumpAndSettle();
    expect(a.bodies['POST /library/materials/5/events'], {'action': 'screenshot_detected'});
    await unmount(t);
  });
}

void videoTests() {
  testWidgets('video streams by signed url with watermark and screen protection', (t) async {
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /library/materials': (200, {'data': [{'id': 8, 'title': 'Лекція', 'type': 'video', 'locked': false}]}),
      'POST /library/materials/8/access': (200, {'url': 'http://x/file/8', 'watermark': {'text': 'Олена П · #1', 'opacity': 0.12}}),
      'POST /library/materials/8/events': (204, null),
    });
    final p = FakeProtector();
    await t.pumpWidget(appWith(a, token: 'tok', extra: [
      screenProtectorProvider.overrideWithValue(p),
      videoViewBuilderProvider.overrideWithValue((url, key) => Text('VIDEO:$url', key: const Key('video'))),
    ]));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.menu_book).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Лекція'));
    await t.pumpAndSettle();

    expect(p.enabled, 1);
    expect(find.text('VIDEO:http://x/file/8'), findsOneWidget);
    expect(find.byKey(const Key('watermark')), findsOneWidget);
    expect(a.calls, isNot(contains('GET http://x/file/8'))); // файл целиком не скачивается

    p.ctrl.add(CaptureEvent.captureStarted);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('video')), findsNothing);
    await unmount(t);
  });
}
