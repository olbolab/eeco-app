import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'locale.dart';
import 'secure_cache.dart';
import 'session.dart';

/// Офлайн-копія атласу (ТЗ M7-6): пакет даних однією мовою + зображення. Усе лежить у зашифрованому
/// сховищі застосунку й стирається при виході з акаунта разом з рештою кешу.
class AtlasOffline {
  AtlasOffline(this._store);
  final CacheStore _store;

  static String _pkgKey(String lang) => 'atlas:pkg:$lang';
  static const _imgIndex = 'atlas:img:index';
  static String _imgKey(int id) => 'atlas:img:$id';

  final _memo = <String, Map<String, dynamic>>{};

  /// Пакет мови [lang] або null, якщо не завантажено.
  Future<Map<String, dynamic>?> package(String lang) async {
    if (_memo[lang] != null) return _memo[lang];
    final b = await _store.read(_pkgKey(lang));
    if (b == null) return null;
    return _memo[lang] = Map<String, dynamic>.from(jsonDecode(utf8.decode(b)) as Map);
  }

  static const _pkgIndex = 'atlas:pkg:index';

  Future<List<String>> _langs() async {
    final b = await _store.read(_pkgIndex);
    return b == null ? [] : (jsonDecode(utf8.decode(b)) as List).cast<String>();
  }

  Future<void> savePackage(String lang, Map<String, dynamic> pkg) async {
    await _store.write(_pkgKey(lang), utf8.encode(jsonEncode(pkg)));
    final langs = await _langs();
    if (!langs.contains(lang)) await _store.write(_pkgIndex, utf8.encode(jsonEncode([...langs, lang])));
    _memo[lang] = pkg;
  }

  Future<Set<int>> imageIds() async {
    final b = await _store.read(_imgIndex);
    return b == null ? <int>{} : (jsonDecode(utf8.decode(b)) as List).cast<int>().toSet();
  }

  Future<Uint8List?> image(int id) => _store.read(_imgKey(id));

  // ---- 2D-карти (етап 3): файл карти лежить під кодом карти; індекс «код → розмір» дозволяє докачати змінений файл ----

  static const _mapIndex = 'atlas:mapimg:index';
  static String _mapKey(String code) => 'atlas:mapimg:$code';

  Future<Map<String, int>> mapImages() async {
    final b = await _store.read(_mapIndex);
    return b == null ? <String, int>{} : (jsonDecode(utf8.decode(b)) as Map).map((k, v) => MapEntry('$k', (v as num).toInt()));
  }

  Future<Uint8List?> mapImage(String code) => _store.read(_mapKey(code));

  Future<void> saveMapImage(String code, int size, List<int> bytes) async {
    await _store.write(_mapKey(code), bytes);
    final idx = await mapImages();
    idx[code] = size;
    await _store.write(_mapIndex, utf8.encode(jsonEncode(idx)));
  }

  Future<void> keepOnlyMaps(Set<String> keep) async {
    final idx = await mapImages();
    for (final code in idx.keys.where((c) => !keep.contains(c))) {
      await _store.delete(_mapKey(code));
    }
    idx.removeWhere((c, _) => !keep.contains(c));
    await _store.write(_mapIndex, utf8.encode(jsonEncode(idx)));
  }

  /// Карти з пакета (порожньо, якщо модуль не було ввімкнено під час завантаження).
  Future<List<Map<String, dynamic>>?> maps(String lang) async => _list(await package(lang), 'maps');

  Future<Map<String, dynamic>?> map(String lang, String code) async => (await maps(lang))?.where((m) => m['code'] == code).firstOrNull;

  Future<void> saveImage(int id, List<int> bytes) async {
    await _store.write(_imgKey(id), bytes);
    final ids = await imageIds();
    if (ids.add(id)) await _store.write(_imgIndex, utf8.encode(jsonEncode(ids.toList())));
  }

  /// Видаляє зображення, яких більше немає в пакеті.
  Future<void> keepOnly(Set<int> keep) async {
    final ids = await imageIds();
    for (final id in ids.difference(keep)) {
      await _store.delete(_imgKey(id));
    }
    await _store.write(_imgIndex, utf8.encode(jsonEncode(ids.intersection(keep).toList())));
  }

  Future<void> clear() async {
    for (final id in await imageIds()) {
      await _store.delete(_imgKey(id));
    }
    await _store.delete(_imgIndex);
    for (final code in (await mapImages()).keys) {
      await _store.delete(_mapKey(code));
    }
    await _store.delete(_mapIndex);
    for (final lang in await _langs()) {
      await _store.delete(_pkgKey(lang));
    }
    await _store.delete(_pkgIndex);
    _memo.clear();
  }

  // ---- читання з пакета (коли немає мережі) ----

  Future<List<Map<String, dynamic>>?> meridians(String lang) async => _list(await package(lang), 'meridians');
  Future<List<Map<String, dynamic>>?> categories(String lang) async => _list(await package(lang), 'categories');

  /// Ділянки тіла, для яких у пакеті є точки (як `/atlas/areas`).
  Future<List<Map<String, dynamic>>?> areas(String lang) async {
    final all = _list(await package(lang), 'points');
    if (all == null) return null;
    final count = <String, int>{};
    for (final p in all) {
      final a = p['body_area'];
      if (a is String) count[a] = (count[a] ?? 0) + 1;
    }
    return [for (final e in count.entries) {'code': e.key, 'points': e.value}];
  }

  /// Та сама вибірка, що й на сервері: меридіан, категорія, пошук за кодом, піньїнем, ієрогліфом і назвою.
  Future<List<Map<String, dynamic>>?> points(String lang, {String? meridian, String? category, String? area, String q = ''}) async {
    final all = _list(await package(lang), 'points');
    if (all == null) return null;
    final term = q.trim().toLowerCase();
    final key = _key(q);
    final out = all.where((p) {
      if (meridian != null && p['meridian'] != meridian.toUpperCase()) return false;
      if (area != null && p['body_area'] != area) return false;
      if (category != null && !((p['categories'] as List?) ?? const []).any((c) => (c as Map)['code'] == category)) return false;
      if (term.isEmpty) return true;
      return (key.isNotEmpty && _key('${p['code']}').startsWith(key)) ||
          '${p['pinyin'] ?? ''}'.toLowerCase().contains(term) ||
          '${p['hanzi'] ?? ''}'.contains(term) ||
          '${p['name'] ?? ''}'.toLowerCase().contains(term);
    });
    return out.take(200).map((p) => {for (final k in const ['code', 'meridian', 'number', 'pinyin', 'hanzi', 'name', 'body_area']) k: p[k]}).toList();
  }

  Future<Map<String, dynamic>?> point(String lang, String code) async {
    final all = _list(await package(lang), 'points');
    final k = _key(code);
    final p = all?.where((e) => _key('${e['code']}') == k).firstOrNull;
    return p == null ? null : {...p, 'favorite': null};
  }

  static String _key(String s) => s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  static List<Map<String, dynamic>>? _list(Map<String, dynamic>? pkg, String k) =>
      (pkg?[k] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

final atlasOfflineProvider = Provider<AtlasOffline>((ref) => AtlasOffline(ref.watch(cacheStoreProvider)));

/// Стан завантаження на екрані «Атлас офлайн».
class AtlasDownload {
  const AtlasDownload({this.running = false, this.done = 0, this.total = 0, this.failed = false, this.upToDate = false});
  final bool running;
  final int done;
  final int total;
  final bool failed;
  final bool upToDate;
}

class AtlasDownloader extends Notifier<AtlasDownload> {
  @override
  AtlasDownload build() => const AtlasDownload();

  /// Завантажує або оновлює копію. Зображення докачуються по одному; уже наявні не качаються повторно,
  /// тож перервану або повторну загрузку можна просто запустити ще раз.
  Future<void> run() async {
    if (state.running) return;
    final api = ref.read(apiProvider);
    final off = ref.read(atlasOfflineProvider);
    final lang = ref.read(localeProvider).languageCode;
    state = const AtlasDownload(running: true);
    try {
      final have = await off.package(lang);
      final r = await api.getMapFresh('/atlas/package?lang=$lang${have == null ? '' : '&version=${have['version']}'}');
      final pkg = r['unchanged'] == true && have != null ? have : r;
      if (pkg != have) await off.savePackage(lang, pkg);
      final images = ((pkg['images'] as List?) ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      final existing = await off.imageIds();
      final todo = images.where((i) => !existing.contains(i['id'])).toList();
      var done = images.length - todo.length;
      final maps = ((pkg['maps'] as List?) ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      final haveMaps = await off.mapImages();
      int mapSize(Map<String, dynamic> m) => ((m['image'] as Map?)?['size'] as num?)?.toInt() ?? 0;
      final mapTodo = maps.where((m) => haveMaps[m['code']] != mapSize(m)).toList();
      done += maps.length - mapTodo.length;
      final total = images.length + maps.length;
      state = AtlasDownload(running: true, done: done, total: total);
      for (final i in todo) {
        final res = await api.dio.get<List<int>>(i['url'] as String, options: Options(responseType: ResponseType.bytes));
        await off.saveImage(i['id'] as int, res.data!);
        state = AtlasDownload(running: true, done: ++done, total: total);
      }
      for (final m in mapTodo) {
        final res = await api.dio.get<List<int>>((m['image'] as Map)['url'] as String, options: Options(responseType: ResponseType.bytes));
        await off.saveMapImage(m['code'] as String, mapSize(m), res.data!);
        state = AtlasDownload(running: true, done: ++done, total: total);
      }
      await off.keepOnly({for (final i in images) i['id'] as int});
      await off.keepOnlyMaps({for (final m in maps) m['code'] as String});
      state = AtlasDownload(done: done, total: total, upToDate: r['unchanged'] == true && todo.isEmpty && mapTodo.isEmpty);
    } on DioException {
      state = AtlasDownload(failed: true, done: state.done, total: state.total);
    } on ApiException {
      state = AtlasDownload(failed: true, done: state.done, total: state.total);
    }
    ref.invalidate(atlasOfflineInfoProvider);
  }

  Future<void> remove() async {
    await ref.read(atlasOfflineProvider).clear();
    state = const AtlasDownload();
    ref.invalidate(atlasOfflineInfoProvider);
  }
}

final atlasDownloaderProvider = NotifierProvider<AtlasDownloader, AtlasDownload>(AtlasDownloader.new);

/// Що лежить на пристрої для поточної мови: null, якщо нічого.
class AtlasOfflineInfo {
  const AtlasOfflineInfo({required this.points, required this.images, required this.imagesTotal, this.generatedAt});
  final int points;
  final int images;
  final int imagesTotal;
  final DateTime? generatedAt;
}

final atlasOfflineInfoProvider = FutureProvider.autoDispose<AtlasOfflineInfo?>((ref) async {
  final off = ref.watch(atlasOfflineProvider);
  final pkg = await off.package(ref.watch(localeProvider).languageCode);
  if (pkg == null) return null;
  final ids = await off.imageIds();
  final maps = ((pkg['maps'] as List?) ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  final haveMaps = await off.mapImages();
  final total = ((pkg['images'] as List?)?.length ?? 0) + maps.length;
  return AtlasOfflineInfo(
    points: (pkg['points'] as List?)?.length ?? 0,
    images: ids.length + maps.where((m) => haveMaps.containsKey(m['code'])).length,
    imagesTotal: total,
    generatedAt: DateTime.tryParse('${pkg['generated_at']}')?.toLocal(),
  );
});
