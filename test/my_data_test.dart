import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

void main() {
  testWidgets('my data: copy export and request deletion (confirm, then pending)', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    String? clip;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'Clipboard.setData') clip = (c.arguments as Map)['text'] as String;
      return null;
    });
    final a = FakeAdapter({
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /me/data-requests': (200, <Object>[]),
      'GET /me/data-export': (200, {'profile': {'phone': '+380671112233'}}),
      'POST /me/data-requests': (201, {'id': 1, 'status': 'new'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.person_outline).last);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('my-data')));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('copy-data')));
    await t.pumpAndSettle();
    expect(clip, contains('+380671112233'));
    // экспорт не кэшируется на устройстве
    expect(a.calls, contains('GET /me/data-export'));

    await t.tap(find.byKey(const Key('delete-data')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('confirm-delete')));
    await t.pumpAndSettle();
    expect(a.calls, contains('POST /me/data-requests'));
    expect(find.byKey(const Key('delete-pending')), findsOneWidget);
    expect(find.byKey(const Key('delete-data')), findsNothing);
  });
}
