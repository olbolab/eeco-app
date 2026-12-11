import 'dart:convert';
import 'dart:typed_data';

import 'secure_cache.dart';

class OfflineCopy {
  OfflineCopy(this.bytes, this.expiresAt, this.watermarkText, this.watermarkOpacity);
  final Uint8List bytes;
  final DateTime expiresAt;
  final String watermarkText;
  final double watermarkOpacity;
}

/// Материалы, сохранённые для чтения без сети. Хранятся только зашифрованными и только пока не истёк срок,
/// заданный сервером (offline_ttl_days). Просроченная копия удаляется при первом обращении.
class OfflineMaterials {
  OfflineMaterials(this._store, {DateTime Function()? now}) : _now = now ?? DateTime.now;
  final CacheStore _store;
  final DateTime Function() _now;

  static String _k(int id) => 'offline:$id';
  static const _index = 'offline:index';

  Future<List<int>> _ids() async {
    final b = await _store.read(_index);
    return b == null ? [] : (jsonDecode(utf8.decode(b)) as List).cast<int>();
  }

  Future<void> save(int id, Uint8List bytes, {required int ttlDays, required String text, required double opacity}) async {
    final meta = utf8.encode(jsonEncode({'exp': _now().add(Duration(days: ttlDays)).toIso8601String(), 'text': text, 'opacity': opacity}));
    final head = ByteData(4)..setUint32(0, meta.length);
    await _store.write(_k(id), [...head.buffer.asUint8List(), ...meta, ...bytes]);
    final ids = await _ids();
    if (!ids.contains(id)) await _store.write(_index, utf8.encode(jsonEncode([...ids, id])));
  }

  Future<OfflineCopy?> load(int id) async {
    final raw = await _store.read(_k(id));
    if (raw == null) return null;
    final n = ByteData.sublistView(raw, 0, 4).getUint32(0);
    final meta = jsonDecode(utf8.decode(raw.sublist(4, 4 + n))) as Map<String, dynamic>;
    final exp = DateTime.parse(meta['exp'] as String);
    if (!exp.isAfter(_now())) {
      await remove(id);
      return null;
    }
    return OfflineCopy(Uint8List.sublistView(raw, 4 + n), exp, meta['text'] as String, (meta['opacity'] as num).toDouble());
  }

  Future<void> remove(int id) async {
    await _store.delete(_k(id));
    await _store.write(_index, utf8.encode(jsonEncode((await _ids()).where((e) => e != id).toList())));
  }

  /// Идентификаторы материалов с действующей офлайн-копией.
  Future<Set<int>> available() async {
    final out = <int>{};
    for (final id in await _ids()) {
      if (await load(id) != null) out.add(id);
    }
    return out;
  }
}
