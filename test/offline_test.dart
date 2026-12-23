import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:eeco_app/core/device_integrity.dart';
import 'package:eeco_app/core/offline_materials.dart';
import 'package:eeco_app/core/session.dart' show deviceIntegrityProvider;
import 'package:eeco_app/core/secure_cache.dart';
import 'package:eeco_app/features/library/library_screen.dart';
import 'package:eeco_app/core/screen_protector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

class _Rooted implements DeviceIntegrity {
  @override
  Future<bool> compromised() async => true;
}

const user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

void main() {
  group('EncryptedFileCache', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('eeco_cache'));
    tearDown(() => dir.deleteSync(recursive: true));
    final key = List<int>.generate(32, (i) => i);

    EncryptedFileCache make([List<int>? k]) => EncryptedFileCache(dir: () async => dir, keyBytes: () async => k ?? key);

    test('round trip; disk content is not plaintext', () async {
      final c = make();
      await c.write('get:/me', utf8.encode('секретне ім\'я Олена'));
      expect(utf8.decode((await c.read('get:/me'))!), 'секретне ім\'я Олена');
      final raw = dir.listSync().whereType<File>().single.readAsBytesSync();
      expect(utf8.decode(raw, allowMalformed: true).contains('Олена'), isFalse);
      expect(dir.listSync().single.path.contains('me'), isFalse); // имя файла не раскрывает ключ
    });

    test('other key or tampered file reads as missing', () async {
      await make().write('k', [1, 2, 3]);
      expect(await make(List<int>.filled(32, 9)).read('k'), isNull);
      await make().write('k2', [1, 2, 3]);
      final f = dir.listSync().whereType<File>().first;
      final b = f.readAsBytesSync()..[20] ^= 1;
      f.writeAsBytesSync(b);
      for (final k in ['k', 'k2']) {
        await make().read(k); // повреждённый возвращает null и удаляется
      }
      expect(await make().read('missing'), isNull);
    });

    test('clear removes everything', () async {
      final c = make();
      await c.write('a', [1]);
      await c.write('b', [2]);
      await c.clear();
      expect(dir.listSync().whereType<File>(), isEmpty);
    });
  });

  group('OfflineMaterials', () {
    test('expires after ttl and is wiped when expired', () async {
      var now = DateTime(2026, 12, 11);
      final store = MemoryCacheStore();
      final o = OfflineMaterials(store, now: () => now);
      await o.save(5, Uint8List.fromList([1, 2, 3]), ttlDays: 7, text: 'Олена · #1', opacity: 0.12);

      var c = (await o.load(5))!;
      expect(c.bytes, [1, 2, 3]);
      expect(c.watermarkText, 'Олена · #1');
      expect(await o.available(), {5});

      now = now.add(const Duration(days: 8));
      expect(await o.load(5), isNull);
      expect(store.data.containsKey('offline:5'), isFalse);
      expect(await o.available(), isEmpty);
    });
  });

  group('app offline', () {
    final lib = {'data': [{'id': 5, 'title': 'Конспект', 'type': 'pdf', 'locked': false}]};
    final routes = {
      'GET /me': (200, user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /seminars': (200, {'data': [{'id': 7, 'title': 'Краніосакральна терапія', 'city': 'Київ', 'seats_left': 3, 'my_registration': null}]}),
      'GET /library/materials': (200, lib),
      'POST /library/materials/5/access': (200, {'url': 'http://x/file/5', 'watermark': {'text': 'Олена П · #1', 'opacity': 0.12}, 'offline': {'allowed': true, 'ttl_days': 7}}),
      'POST /library/materials/5/events': (204, null),
    };

    List<Override> pdf() => [
          screenProtectorProvider.overrideWithValue(FakeProtector()),
          pdfViewBuilderProvider.overrideWithValue((bytes, name) => Text('PDF:${bytes.length}', key: const Key('pdf'))),
        ];

    testWidgets('seminar list is served from encrypted cache without network, with offline banner', (t) async {
      final cache = MemoryCacheStore();
      final online = FakeAdapter(Map.of(routes));
      await t.pumpWidget(appWith(online, token: 'tok', cache: cache, extra: pdf()));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('tile:/seminars')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('offline-banner')), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));

      final off = FakeAdapter(Map.of(routes))..offline = true;
      await t.pumpWidget(appWith(off, token: 'tok', cache: cache, extra: pdf()));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('tile:/seminars')));
      await t.pumpAndSettle();
      expect(find.text('Краніосакральна терапія'), findsOneWidget);
      expect(find.byKey(const Key('offline-banner')), findsOneWidget);
      expect(find.text('Немає мережі: показано збережені дані'), findsOneWidget);
    });

    testWidgets('material opened online is readable offline; revoked access removes the copy', (t) async {
      final cache = MemoryCacheStore();
      final online = FakeAdapter(Map.of(routes))..raw['GET http://x/file/5'] = [37, 80, 68, 70];
      await t.pumpWidget(appWith(online, token: 'tok', cache: cache, extra: pdf()));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.menu_book).last);
      await t.pumpAndSettle();
      await t.tap(find.text('Конспект'));
      await t.pumpAndSettle();
      expect(find.text('PDF:4'), findsOneWidget);
      expect(cache.data.keys, contains('offline:5'));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));

      // без сети: список из кеша, отметка «доступно офлайн», файл из зашифрованной копии
      final off = FakeAdapter(Map.of(routes))..offline = true;
      await t.pumpWidget(appWith(off, token: 'tok', cache: cache, extra: pdf()));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.menu_book).last);
      await t.pumpAndSettle();
      expect(find.byKey(const Key('offline-mark')), findsOneWidget);
      await t.tap(find.text('Конспект'));
      await t.pumpAndSettle();
      expect(find.text('PDF:4'), findsOneWidget);
      expect(find.byKey(const Key('watermark')), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));

      // сервер ответил «доступ закрыт» — копия удаляется
      final denied = FakeAdapter({...routes, 'POST /library/materials/5/access': (403, {'code': 'material.level_required'})});
      await t.pumpWidget(appWith(denied, token: 'tok', cache: cache, extra: pdf()));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.menu_book).last);
      await t.pumpAndSettle();
      await t.tap(find.text('Конспект'));
      await t.pumpAndSettle();
      expect(cache.data.keys, isNot(contains('offline:5')));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('401 wipes cache and offline copies', (t) async {
      final cache = MemoryCacheStore()..data['offline:5'] = Uint8List(3)..data['get:/seminars'] = Uint8List(3);
      final a = FakeAdapter({'GET /me': (401, {'code': 'auth.unauthenticated'})});
      await t.pumpWidget(appWith(a, token: 'old', cache: cache));
      await t.pumpAndSettle();
      expect(cache.data, isEmpty);
    });

    testWidgets('rooted device: material opens but no offline copy is saved', (t) async {
      final cache = MemoryCacheStore();
      final online = FakeAdapter(Map.of(routes))..raw['GET http://x/file/5'] = [37, 80, 68, 70];
      await t.pumpWidget(appWith(online, token: 'tok', cache: cache, extra: [...pdf(), deviceIntegrityProvider.overrideWithValue(_Rooted())]));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.menu_book).last);
      await t.pumpAndSettle();
      await t.tap(find.text('Конспект'));
      await t.pumpAndSettle();
      expect(find.text('PDF:4'), findsOneWidget);
      expect(cache.data.keys, isNot(contains('offline:5')));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('offline copy not allowed: without network the viewer explains why nothing opens', (t) async {
      final cache = MemoryCacheStore();
      final noCopy = {...routes, 'POST /library/materials/5/access': (200, {'url': 'http://x/file/5', 'watermark': {'text': 'Олена П · #1', 'opacity': 0.12}, 'offline': {'allowed': false, 'ttl_days': 30}})};
      final online = FakeAdapter(Map.of(noCopy))..raw['GET http://x/file/5'] = [37, 80, 68, 70];
      await t.pumpWidget(appWith(online, token: 'tok', cache: cache, extra: pdf()));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.menu_book).last);
      await t.pumpAndSettle();
      await t.tap(find.text('Конспект'));
      await t.pumpAndSettle();
      expect(cache.data.keys, isNot(contains('offline:5')));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));

      final off = FakeAdapter(Map.of(noCopy))..offline = true;
      await t.pumpWidget(appWith(off, token: 'tok', cache: cache, extra: pdf()));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.menu_book).last);
      await t.pumpAndSettle();
      await t.tap(find.text('Конспект'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('no-offline-copy')), findsOneWidget);
      expect(find.textContaining('не збережено для перегляду без мережі'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
  });
}
