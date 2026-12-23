import 'package:eeco_app/core/api.dart';
import 'package:eeco_app/core/secure_cache.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  ApiClient client(FakeAdapter a, CacheStore cache, List<(int, int, int)> states) => ApiClient(
      tokens: MemoryTokenStore()..write('t'), dio: Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = a, cache: cache, onQueue: (p, s, r) => states.add((p, s, r)));

  test('offline actions wait, the newest one wins, and they are sent before the next read', () async {
    final a = FakeAdapter({'PUT /me/assignments/1/done': (204, null), 'DELETE /me/assignments/1/done': (204, null), 'POST /notifications/5/read': (422, {'code': 'x'}), 'GET /me': (200, {'id': 1})});
    final states = <(int, int, int)>[];
    final api = client(a, MemoryCacheStore(), states);
    a.offline = true;
    expect(await api.sendOrQueue('PUT', '/me/assignments/1/done', body: <String, dynamic>{}), isFalse);
    expect(await api.sendOrQueue('DELETE', '/me/assignments/1/done'), isFalse);
    expect(await api.sendOrQueue('POST', '/notifications/5/read'), isFalse);
    expect(states.last, (2, 0, 0));

    a.offline = false;
    a.calls.clear();
    await api.getMap('/me');
    // черга — перед читанням; замінену дію не надсилаємо, відхилену сервером не повторюємо
    expect(a.calls, ['DELETE /me/assignments/1/done', 'POST /notifications/5/read', 'GET /me']);
    expect(states.last, (0, 1, 1));
  });

  test('a temporary server error keeps the action in the queue; a refusal while online is thrown, not queued', () async {
    final a = FakeAdapter({'PUT /a': (503, {'code': 'x'}), 'PUT /b': (422, {'code': 'closed'})});
    final api = client(a, MemoryCacheStore(), []);
    a.offline = true;
    await api.sendOrQueue('PUT', '/a', body: <String, dynamic>{});
    a.offline = false;
    await api.queue!.flush();
    expect(await api.queue!.pending, 1);
    await expectLater(api.sendOrQueue('PUT', '/b', body: <String, dynamic>{}), throwsA(isA<ApiException>()));
    expect(await api.queue!.pending, 1);
  });

  testWidgets('an assignment marked without network stays marked and the banner counts it', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = FakeAdapter({
      'GET /me': (200, {'id': 1, 'first_name': 'А', 'last_name': 'Б', 'phone': '+380670000001', 'roles': ['student']}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/assignments': (200, {'data': [{'id': 1, 'title': 'Конспект', 'seminar': 'С', 'done': false}]}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/assignments'));
    await t.pumpAndSettle();
    a.offline = true;
    await t.tap(find.byKey(const Key('assignment:1')));
    await t.pumpAndSettle(const Duration(seconds: 2));
    expect(t.widget<CheckboxListTile>(find.byKey(const Key('assignment:1'))).value, isTrue);
    expect(find.text('Без мережі: збережено, надішлеться пізніше'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
