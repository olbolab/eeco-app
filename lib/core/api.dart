import 'package:flutter/foundation.dart';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderContainer;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'config.dart';
import 'demo.dart';
import 'offline_queue.dart';
import 'secure_cache.dart';

/// Ошибка API в формате problem+json (поле `code` стабильно, текст для пользователя берётся из l10n по коду).
class ApiException implements Exception {
  ApiException(this.status, this.code, [this.message]);
  final int status;
  final String code;
  final String? message;
  bool get isNetwork => status == 0;
  @override
  String toString() => 'ApiException($status, $code)';
}

/// Повтор невдалих запитів (Riverpod): відмову сервера (4xx, крім 429) повторювати марно — екран показує її одразу.
Duration? apiRetry(int count, Object error) {
  if (error is ApiException && error.status >= 400 && error.status < 500 && error.status != 429) return null;
  // Без мережі не крутимо індикатор десятки секунд: дві швидкі спроби, далі пояснення й кнопка «Повторити».
  if (error is ApiException && error.isNetwork) return count >= 2 ? null : Duration(milliseconds: 300 * (count + 1));
  return count >= 3 ? null : ProviderContainer.defaultRetry(count, error);
}

abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  static const _k = 'access_token';
  final _s = const FlutterSecureStorage();
  @override
  Future<String?> read() => _s.read(key: _k);
  @override
  Future<void> write(String token) => _s.write(key: _k, value: token);
  @override
  Future<void> clear() => _s.delete(key: _k);
}

class MemoryTokenStore implements TokenStore {
  String? _t;
  @override
  Future<String?> read() async => _t;
  @override
  Future<void> write(String token) async => _t = token;
  @override
  Future<void> clear() async => _t = null;
}

/// Версія застосунку для сервера (статистика за версіями). Виставляється під час запуску; у тестах порожня й не передається.
String? apiAppVersion;

/// Платформа для сервера: правила «кому показувати розділ» і список пристроїв.
String apiPlatform() => kIsWeb ? 'web' : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');

class ApiClient {
  ApiClient({required this.tokens, Dio? dio, this.onUnauthorized, this.deviceId = 'unknown', this.locale, this.cache, this.onStale, this.onFresh, this.onQueue})
      : dio = dio ?? Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl, connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 20))) {
    if (kDemo) this.dio.httpClientAdapter = DemoAdapter();
    this.dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) async {
      final t = await tokens.read();
      if (t != null) o.headers['Authorization'] = 'Bearer $t';
      o.headers['X-Device-Id'] = deviceId;
      o.headers['X-Platform'] = apiPlatform();
      final lang = await locale?.call();
      if (lang != null) o.headers['X-App-Locale'] = lang;
      final v = apiAppVersion;
      if (v != null) o.headers['X-App-Version'] = v;
      o.headers['Accept'] = 'application/json';
      h.next(o);
    }));
  }

  final Dio dio;
  final TokenStore tokens;
  final String deviceId;
  /// Мова інтерфейсу: нею сервер складає push і центр сповіщень.
  final Future<String> Function()? locale;
  final void Function()? onUnauthorized;
  final CacheStore? cache;
  /// Ответ взят из локального кеша (нет сети) / получен с сервера — для индикатора «офлайн».
  /// [savedAt] — коли збережену відповідь отримали з сервера.
  final void Function(DateTime? savedAt)? onStale;
  final void Function()? onFresh;

  /// Стан черги відкладених дій: скільки чекає, скільки надіслано й скільки відхилено.
  final void Function(int pending, int sent, int rejected)? onQueue;
  late final OfflineQueue? queue = cache == null ? null : OfflineQueue(cache: cache!, dio: dio, onChanged: onQueue);

  Future<T> _call<T>(Future<Response<dynamic>> Function() f, T Function(dynamic) map) async {
    try {
      final r = await f();
      return map(r.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode ?? 0;
      if (status == 401) onUnauthorized?.call();
      final d = e.response?.data;
      final code = d is Map && d['code'] is String ? d['code'] as String : (status == 0 ? 'network' : 'http_$status');
      throw ApiException(status, code, d is Map ? d['title']?.toString() : null);
    }
  }

  /// GET с запасным режимом: при успехе ответ шифруется в кеш, без сети отдаётся последний сохранённый.
  Future<T> _cachedGet<T>(String p, T Function(dynamic) map) async {
    final key = 'get:$p';
    try {
      // Спершу відкладені дії, щоб свіжа відповідь уже їх враховувала.
      if (await queue?.flush() == false) throw ApiException(0, 'network');
      final r = await _call(() => dio.get(p), (d) => d);
      onFresh?.call();
      await cache?.write(key, utf8.encode(jsonEncode(r)));
      await cache?.write('at:$key', utf8.encode(DateTime.now().toIso8601String()));
      return map(r);
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      final b = await cache?.read(key);
      if (b == null) rethrow;
      final at = await cache?.read('at:$key');
      onStale?.call(at == null ? null : DateTime.tryParse(utf8.decode(at)));
      return map(jsonDecode(utf8.decode(b)));
    }
  }

  /// Дія, яку можна виконати пізніше: без мережі стає в чергу. `true` — сервер уже прийняв, `false` — відкладено.
  /// Відмову сервера, як і в інших запитах, кидає [ApiException]. [key] — що змінює дія (типово адреса).
  Future<bool> sendOrQueue(String method, String p, {Object? body, String? key}) async {
    final k = key ?? p;
    try {
      await _call(() => dio.request<dynamic>(p, data: body, options: Options(method: method)), (_) {});
      await queue?.forget(k);
      return true;
    } on ApiException catch (e) {
      if (!e.isNetwork || queue == null) rethrow;
      await queue!.add((key: k, method: method, path: p, body: body));
      return false;
    }
  }

  /// Править збережену відповідь GET [p], щоб без мережі екран показував уже зроблену дію.
  Future<void> patchCache(String p, void Function(Map<String, dynamic> json) edit) async {
    final key = 'get:$p';
    final b = await cache?.read(key);
    if (b == null) return;
    final json = jsonDecode(utf8.decode(b)) as Map<String, dynamic>;
    edit(json);
    await cache!.write(key, utf8.encode(jsonEncode(json)));
  }

  Future<Map<String, dynamic>> getMap(String p) => _cachedGet(p, (d) => Map<String, dynamic>.from(d as Map));
  /// GET без кешу: для одноразових підписаних посилань, які не можна показувати застарілими.
  Future<Map<String, dynamic>> getMapFresh(String p) => _call(() => dio.get(p), (d) => Map<String, dynamic>.from(d as Map));
  Future<List<Map<String, dynamic>>> getList(String p) =>
      _cachedGet(p, (d) => (d['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList());
  Future<Map<String, dynamic>> post(String p, [Object? body]) =>
      _call(() => dio.post(p, data: body), (d) => d is Map ? Map<String, dynamic>.from(d) : <String, dynamic>{});
  Future<void> delete(String p) => _call(() => dio.delete(p), (_) {});
  Future<Map<String, dynamic>> putMap(String p, Object body) =>
      _call(() => dio.put(p, data: body), (d) => d is Map ? Map<String, dynamic>.from(d) : <String, dynamic>{});
  /// Загрузка одного файла (multipart): поле [field] с содержимым [bytes] плюс текстовые [fields].
  Future<Map<String, dynamic>> postFile(String p, {required String field, required String filename, required List<int> bytes, Map<String, String> fields = const {}}) => _call(
        () => dio.post(p, data: FormData.fromMap({...fields, field: MultipartFile.fromBytes(bytes, filename: filename)}), options: Options(sendTimeout: const Duration(minutes: 5), receiveTimeout: const Duration(minutes: 2))),
        (d) => d is Map ? Map<String, dynamic>.from(d) : <String, dynamic>{},
      );
  Future<void> put(String p, Object body) => _call(() => dio.put(p, data: body), (_) {});
}
