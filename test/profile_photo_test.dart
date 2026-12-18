import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:eeco_app/core/file_pick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Map<String, (int, Object?)> routes({String? photo}) => {
      'GET /me': (200, {'id': 1, 'first_name': 'Ірина', 'last_name': 'К', 'phone': '+380670000001', 'roles': [], 'photo_url': photo}),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'POST /me/photo': (200, {'photo_url': 'https://x/photos/1?sig=1'}),
      'DELETE /me/photo': (204, null),
    };

Future<void> openProfile(WidgetTester t) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  testWidgets('user adds own photo from the profile', (t) async {
    await openProfile(t);
    final a = FakeAdapter(routes());
    await t.pumpWidget(appWith(a, token: 'tok', extra: [
      filePickProvider.overrideWithValue((_) async => PickedFile('me.jpg', Uint8List.fromList([255, 216, 255, 224]))),
    ]));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.person_outline).last);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('profile-photo')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('photo-remove')), findsNothing); // фото ще немає
    await t.tap(find.byKey(const Key('photo-pick')));
    await t.pumpAndSettle();
    final body = a.bodies['POST /me/photo'] as FormData;
    expect(body.files.single.key, 'photo');
    expect(body.files.single.value.filename, 'me.jpg');
  });

  testWidgets('user removes own photo', (t) async {
    await openProfile(t);
    final a = FakeAdapter(routes(photo: 'https://x/photos/1?sig=1'));
    await t.pumpWidget(appWith(a, token: 'tok'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.person_outline).last);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('profile-photo')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('photo-remove')));
    await t.pumpAndSettle();
    expect(a.calls, contains('DELETE /me/photo'));
  });
}
