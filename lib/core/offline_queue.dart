import 'dart:convert';

import 'package:dio/dio.dart';

import 'secure_cache.dart';

/// Дія, яку зробили без мережі. [key] — що саме вона змінює: новіша дія з тим самим ключем замінює старішу.
typedef PendingAction = ({String key, String method, String path, Object? body});

/// Черга відкладених дій (ТЗ M0-5). Сюди потрапляють лише дії, які безпечно повторити пізніше: позначки «виконано»
/// й «прочитано», обрані точки та нотатки, проходження уроку, відмітки відвідуваності викладача.
/// Запис на семінар і самовідмітка за кодом у чергу не ставляться: їм потрібна мережа зараз.
/// Черга лежить у тому ж зашифрованому кеші, що й дані: вихід з акаунта її стирає.
class OfflineQueue {
  OfflineQueue({required this.cache, required this.dio, this.onChanged});
  final CacheStore cache;
  final Dio dio;

  /// Скільки дій чекає; скільки щойно надіслано й скільки сервер не прийняв.
  final void Function(int pending, int sent, int rejected)? onChanged;

  static const _store = 'queue:v1';
  Future<void> _tail = Future.value();

  /// Операції з чергою виконуються по одній, щоб дві дії не затерли одна одну.
  Future<T> _locked<T>(Future<T> Function() f) {
    final r = _tail.then((_) => f());
    _tail = r.then((_) {}, onError: (_) {});
    return r;
  }

  Future<List<PendingAction>> _load() async {
    final b = await cache.read(_store);
    if (b == null) return [];
    try {
      return [
        for (final a in jsonDecode(utf8.decode(b)) as List)
          (key: a['key'] as String, method: a['method'] as String, path: a['path'] as String, body: a['body']),
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<PendingAction> q) => cache.write(_store, utf8.encode(jsonEncode([for (final a in q) {'key': a.key, 'method': a.method, 'path': a.path, 'body': a.body}])));

  Future<void> add(PendingAction action) => _locked(() async {
        final q = [...(await _load()).where((a) => a.key != action.key), action];
        await _save(q);
        onChanged?.call(q.length, 0, 0);
      });

  /// Дію вже виконано напряму: старіша з тим самим ключем більше не потрібна.
  Future<void> forget(String key) => _locked(() async {
        final q = await _load();
        final rest = q.where((a) => a.key != key).toList();
        if (rest.length == q.length) return;
        await _save(rest);
        onChanged?.call(rest.length, 0, 0);
      });

  /// Надсилає чергу по порядку. `false` — мережі все ще немає.
  Future<bool> flush() => _locked(() async {
        var q = await _load();
        if (q.isEmpty) return true;
        var sent = 0, rejected = 0, online = true;
        while (q.isNotEmpty) {
          final a = q.first;
          try {
            await dio.request<dynamic>(a.path, data: a.body, options: Options(method: a.method));
            sent++;
          } on DioException catch (e) {
            final status = e.response?.statusCode ?? 0;
            // Немає мережі, сесія закінчилась або сервер тимчасово не приймає: лишаємо в черзі.
            if (status == 0 || status == 401 || status == 429 || status >= 500) {
              online = status != 0;
              break;
            }
            rejected++; // сервер відмовив по суті (наприклад, минув строк відмітки): повторювати марно
          }
          q = q.sublist(1);
          await _save(q);
        }
        if (sent + rejected > 0) onChanged?.call(q.length, sent, rejected);
        return online;
      });

  Future<int> get pending => _locked(() async => (await _load()).length);
}
