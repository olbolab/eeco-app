import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:eeco_app/core/api.dart';
import 'package:eeco_app/core/router.dart';
import 'package:eeco_app/core/session.dart';
import 'package:eeco_app/main.dart';
import 'package:eeco_app/core/screen_protector.dart';
import 'package:eeco_app/core/secure_cache.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';

/// Подменяет сеть: ответы по "METHOD /path".
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.routes);
  final Map<String, (int, Object?)> routes;
  bool offline = false;
  final calls = <String>[];
  final bodies = <String, Object?>{};
  final raw = <String, List<int>>{};

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<List<int>>? body, Future<void>? cancel) async {
    final key = '${o.method} ${o.path}';
    if (offline) throw DioException(requestOptions: o, type: DioExceptionType.connectionError);
    calls.add(key);
    if (o.data != null) bodies[key] = o.data;
    if (raw.containsKey(key)) return ResponseBody.fromBytes(raw[key]!, 200);
    final r = routes[key] ?? (404, {'code': 'not_found'});
    return ResponseBody.fromString(jsonEncode(r.$2), r.$1, headers: {Headers.contentTypeHeader: ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}

Widget appWith(FakeAdapter a, {String? token, CacheStore? cache, String initial = '/home', List<Override> extra = const []}) {
  cache ??= MemoryCacheStore();
  final store = MemoryTokenStore();
  if (token != null) store.write(token);
  final dio = Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = a;
  return ProviderScope(overrides: [
    tokenStoreProvider.overrideWithValue(store),
    cacheStoreProvider.overrideWithValue(cache),
    apiProvider.overrideWith((ref) => ApiClient(tokens: store, dio: dio, cache: cache, onStale: (at) => Future.microtask(() => ref.read(offlineFlagProvider.notifier).set(true)), onFresh: () => Future.microtask(() => ref.read(offlineFlagProvider.notifier).set(false)), onUnauthorized: () => ref.read(sessionProvider.notifier).signedOut())),
    initialRouteProvider.overrideWithValue(initial),
    ...extra,
  ], child: const EecoApp());
}


class FakeProtector implements ScreenProtector {
  final ctrl = StreamController<CaptureEvent>.broadcast();
  int enabled = 0, disabled = 0;
  @override
  Future<void> enable() async => enabled++;
  @override
  Future<void> disable() async => disabled++;
  @override
  Stream<CaptureEvent> get events => ctrl.stream;
}
