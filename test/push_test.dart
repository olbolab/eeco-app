import 'dart:async';

import 'package:eeco_app/core/push.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

class FakeGateway implements PushGateway {
  FakeGateway(this.token);
  final String? token;
  final tokens = StreamController<String>.broadcast();
  final fg = StreamController<PushMessage>.broadcast();
  final op = StreamController<PushMessage>.broadcast();
  @override
  Future<String?> start() async => token;
  @override
  Future<bool> needsPermission() async => false;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Stream<String> get tokenRefreshed => tokens.stream;
  @override
  Stream<PushMessage> get foreground => fg.stream;
  @override
  Stream<PushMessage> get opened => op.stream;
}

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

FakeAdapter adapter() => FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 2}),
      'GET /notifications': (200, {'data': []}),
      'GET /seminars': (200, {'data': []}),
      'GET /seminars/7': (200, {'data': {'id': 7, 'title': 'Краніосакральна терапія', 'changes': []}}),
      'PUT /devices/current/push-token': (204, null),
    });

void main() {
  test('deeplinks map to screens', () {
    expect(locationForDeeplink('eeco://seminar/7'), '/seminars/7');
    expect(locationForDeeplink('eeco://library/3'), '/library');
    expect(locationForDeeplink('https://evil.example/x'), '/notifications');
    expect(locationForDeeplink(null), '/notifications');
  });

  testWidgets('signed-in user registers device token, refreshed token is re-sent, unread badge shown', (t) async {
    final a = adapter();
    final gw = FakeGateway('fcm-1');
    await t.pumpWidget(appWith(a, token: 'tok', extra: [pushGatewayProvider.overrideWithValue(gw)]));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /devices/current/push-token'], {'token': 'fcm-1'});
    expect(find.text('2'), findsOneWidget); // бейдж непрочитанных

    gw.tokens.add('fcm-2');
    await t.pumpAndSettle();
    expect(a.bodies['PUT /devices/current/push-token'], {'token': 'fcm-2'});
  });

  testWidgets('tapping a push opens the seminars screen; foreground push refreshes unread count', (t) async {
    final a = adapter();
    final gw = FakeGateway('fcm-1');
    await t.pumpWidget(appWith(a, token: 'tok', extra: [pushGatewayProvider.overrideWithValue(gw)]));
    await t.pumpAndSettle();

    final before = a.calls.where((c) => c == 'GET /notifications/unread-count').length;
    gw.fg.add(const PushMessage(title: 'x'));
    await t.pumpAndSettle();
    expect(a.calls.where((c) => c == 'GET /notifications/unread-count').length, greaterThan(before));

    gw.op.add(const PushMessage(deeplink: 'eeco://seminar/7'));
    await t.pumpAndSettle();
    expect(a.calls, contains('GET /seminars/7'));
    expect(find.byKey(const Key('seminar-title')), findsOneWidget);
  });

  testWidgets('foreground push reports delivered, tapping it reports opened; push without id sends nothing', (t) async {
    final a = adapter();
    a.routes['POST /notifications/42/event'] = (204, null);
    final gw = FakeGateway('fcm-1');
    await t.pumpWidget(appWith(a, token: 'tok', extra: [pushGatewayProvider.overrideWithValue(gw)]));
    await t.pumpAndSettle();

    gw.fg.add(const PushMessage(title: 'x', notificationId: 42));
    await t.pumpAndSettle();
    expect(a.bodies['POST /notifications/42/event'], {'event': 'delivered'});

    gw.op.add(const PushMessage(deeplink: 'eeco://library', notificationId: 42));
    await t.pumpAndSettle();
    expect(a.bodies['POST /notifications/42/event'], {'event': 'opened'});

    final before = a.calls.where((c) => c.contains('/event')).length;
    gw.fg.add(const PushMessage(title: 'no id'));
    await t.pumpAndSettle();
    expect(a.calls.where((c) => c.contains('/event')).length, before);
  });

  testWidgets('without Firebase configuration (no token) the app still works and sends nothing', (t) async {
    final a = adapter();
    await t.pumpWidget(appWith(a, token: 'tok', extra: [pushGatewayProvider.overrideWithValue(FakeGateway(null))]));
    await t.pumpAndSettle();
    expect(a.calls, isNot(contains('PUT /devices/current/push-token')));
    expect(find.byKey(const Key('tile:/seminars')), findsOneWidget);
  });
}
