import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/offline_materials.dart';
import '../../core/screen_protector.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../core/web_test.dart';
import '../../core/retry_view.dart';
import 'image_view.dart';
import 'interactive_view.dart';
import 'lock_text.dart';
import 'library_tree.dart';
import 'pdf_view.dart';
import 'video_view.dart';
import '../../core/skeleton.dart';

/// Материалы с действующей офлайн-копией.
final offlineIdsProvider = FutureProvider.autoDispose<Set<int>>((ref) => ref.watch(offlineMaterialsProvider).available());

/// Що показувати: усе, вибране чи нещодавно відкрите.
enum LibraryMode { all, favorites, recent }

/// Запит до списку: категорія, рядок пошуку й режим. Record має порівняння за значенням, тож годиться як ключ family.
typedef LibraryQuery = ({String? category, String q, LibraryMode mode, int? level, String? topic});

String libraryPath(LibraryQuery k) {
  final p = <String>[
    if (k.category != null) 'category=${Uri.encodeQueryComponent(k.category!)}',
    if (k.level != null) 'level=${k.level}',
    if (k.topic != null) 'topic=${Uri.encodeQueryComponent(k.topic!)}',
    if (k.q.trim().isNotEmpty) 'q=${Uri.encodeQueryComponent(k.q.trim())}',
    if (k.mode == LibraryMode.favorites) 'favorite=1',
    if (k.mode == LibraryMode.recent) 'recent=1',
  ];
  return p.isEmpty ? '/library/materials' : '/library/materials?${p.join('&')}';
}

final libraryProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, LibraryQuery>((ref, k) => ref.watch(apiProvider).getList(libraryPath(k)));

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key, this.category, this.title, this.level, this.topic});
  final String? category;
  final int? level;
  final String? topic;
  final String? title;

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _q = '';
  LibraryMode _mode = LibraryMode.all;

  LibraryQuery get _key => (category: widget.category, q: _q, mode: _mode, level: widget.level, topic: widget.topic);

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQuery(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _q = v.trim());
    });
  }

  Future<void> _toggleFavorite(Map<String, dynamic> m) async {
    final l = AppLocalizations.of(context);
    final api = ref.read(apiProvider);
    final path = '/library/materials/${m['id']}/favorite';
    try {
      if (m['favorite'] == true) {
        await api.delete(path);
      } else {
        await api.put(path, <String, dynamic>{});
      }
      ref.invalidate(libraryProvider);
    } on ApiException {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.networkError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(libraryProvider(_key));
    final offline = ref.watch(offlineIdsProvider).asData?.value ?? const <int>{};
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? l.tabMaterials), actions: [
        if (widget.title == null)
          IconButton(
            key: const Key('library-tree'),
            tooltip: l.libraryStructure,
            icon: const Icon(Icons.account_tree_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LibraryTreeScreen())),
          ),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: TextField(
            key: const Key('library-search'),
            controller: _search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l.librarySearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('library-search-clear'),
                      tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        _debounce?.cancel();
                        setState(() => _q = '');
                      },
                    ),
            ),
            onChanged: (v) {
              setState(() {}); // показати або сховати «хрестик»
              _onQuery(v);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(spacing: 8, children: [
            for (final (mode, label) in [(LibraryMode.all, l.libraryAll), (LibraryMode.favorites, l.libraryFavorites), (LibraryMode.recent, l.libraryRecent)])
              ChoiceChip(key: Key('library-mode-${mode.name}'), label: Text(label), selected: _mode == mode, onSelected: (_) => setState(() => _mode = mode)),
          ]),
        ),
        Expanded(
          child: async.when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(libraryProvider(_key))),
            data: (items) => items.isEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_emptyText(l), key: const Key('library-empty'), textAlign: TextAlign.center)))
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(libraryProvider(_key)),
                    child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [for (final m in items) _tile(context, l, m, offline)]),
                  ),
          ),
        ),
      ]),
    );
  }

  String _emptyText(AppLocalizations l) {
    if (_q.isNotEmpty) return l.libraryNothingFound;
    return switch (_mode) { LibraryMode.favorites => l.libraryNoFavorites, LibraryMode.recent => l.libraryNoRecent, LibraryMode.all => l.empty };
  }

  String _typeName(AppLocalizations l, String type) => switch (type) {
        'pdf' => 'PDF',
        'gif' => 'GIF',
        'image' => l.materialTypeImage,
        'video' => l.materialTypeVideo,
        'audio' => l.materialTypeAudio,
        'interactive' => l.materialTypeInteractive,
        'text' => l.materialTypeText,
        _ => type,
      };

  /// Тип, автор, тема й теги: те, за чим матеріал шукають.
  String _subtitle(AppLocalizations l, Map<String, dynamic> m) {
    final tags = (m['tags'] as List?)?.map((t) => '#$t').join(' ') ?? '';
    final parts = <String>[
      _typeName(l, m['type'] as String),
      if (m['author'] is String && (m['author'] as String).isNotEmpty) m['author'] as String,
      if (m['topic'] is String && (m['topic'] as String).isNotEmpty) m['topic'] as String,
    ];
    return [parts.join(' · '), if (tags.isNotEmpty) tags].join('\n');
  }

  Widget _tile(BuildContext context, AppLocalizations l, Map<String, dynamic> m, Set<int> offline) {
    final locked = m['locked'] == true;
    return ListTile(
      key: Key('material-${m['id']}'),
      leading: Icon(locked ? Icons.lock_outline : switch (m['type']) { 'audio' => Icons.headphones_outlined, 'video' => Icons.play_circle_outline, 'image' || 'gif' => Icons.image_outlined, 'interactive' => Icons.touch_app_outlined, 'text' => Icons.article_outlined, _ => Icons.description_outlined }),
      title: Row(children: [
        Flexible(child: Text(m['title'] as String)),
        if (m['is_new'] == true) ...[
          const SizedBox(width: 8),
          Container(
            key: const Key('new-badge'),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: EecoColors.yellow, borderRadius: BorderRadius.circular(8)),
            child: Text(l.libraryNew, style: const TextStyle(color: EecoColors.ink, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        ],
      ]),
      subtitle: locked ? Text(lockReason(l, m)) : Text(_subtitle(l, m), key: Key('material-sub-${m['id']}')),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (offline.contains(m['id'])) const Icon(Icons.download_done, key: Key('offline-mark')),
        if (!locked)
          IconButton(
            key: Key('favorite-${m['id']}'),
            tooltip: m['favorite'] == true ? l.libraryRemoveFavorite : l.libraryAddFavorite,
            icon: Icon(m['favorite'] == true ? Icons.star : Icons.star_border),
            onPressed: () => _toggleFavorite(m),
          ),
      ]),
      // Після перегляду список оновлюється: зникає «Нове», матеріал потрапляє до «Нещодавніх».
      onTap: locked ? null : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MaterialViewer(material: m))).then((_) => ref.invalidate(libraryProvider)),
    );
  }
}

/// Матеріал за посиланням зі сповіщення (eeco://material/7). Права перевіряє сервер: закритий показує причину.
class MaterialLinkScreen extends ConsumerWidget {
  const MaterialLinkScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    Widget page(Widget body) => Scaffold(appBar: AppBar(title: Text(l.tabMaterials)), body: body);
    return ref.watch(materialByIdProvider(id)).when(
          loading: () => page(const SkeletonList()),
          error: (e, _) => page(RetryView(error: e, onRetry: () => ref.invalidate(materialByIdProvider(id)))),
          data: (rows) {
            final m = rows.where((x) => x['id'] == id).firstOrNull;
            if (m == null) return page(Center(key: const Key('material-missing'), child: Text(l.empty)));
            if (m['locked'] == true) {
              return page(ListTile(key: const Key('material-locked'), leading: const Icon(Icons.lock_outline), title: Text(m['title'] as String), subtitle: Text(lockReason(l, m))));
            }
            return MaterialViewer(material: m);
          },
        );
  }
}

final materialByIdProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, int>((ref, id) => ref.watch(apiProvider).getList('/library/materials?id=$id'));

/// Чому матеріал закрито (за lock_meta сервера).
String lockReason(AppLocalizations l, Map<String, dynamic> m) {
  final meta = m['lock_meta'];
  if (meta is! Map) return l.locked;
  final level = meta['required_level'];
  if (level is int) return levelLockText(l, level);
  final seminars = meta['seminars'];
  if (seminars is List && seminars.isNotEmpty) return l.lockedSeminar(seminars.join(', '));
  final groups = meta['groups'];
  if (groups is List && groups.isNotEmpty) return l.lockedGroup(groups.join(', '));
  return l.locked;
}

/// Как показать PDF. В тестах подменяется (pdfrx требует нативную библиотеку).
typedef PdfViewBuilder = Widget Function(Uint8List bytes, String name);
/// Как показать видео по подписанной ссылке (подменяется в тестах).
/// Інтерактивна сторінка (HTML). У тестах підміняється (WebView потребує нативної платформи).
final interactiveViewBuilderProvider = Provider<Widget Function(String html)>((_) => (html) => kIsWeb ? const WebTestUnsupported() : InteractiveView(html: html));

final videoViewBuilderProvider = Provider<Widget Function(String url, String memoryKey)>((_) => (url, key) => VideoView(url: url, memoryKey: key));

final pdfViewBuilderProvider = Provider<PdfViewBuilder>((_) => (bytes, name) => PdfReader(bytes: bytes, name: name));

/// Просмотр защищённого материала: подписанная ссылка живёт 5 минут, файл держится только в памяти,
/// на время просмотра включена защита экрана, поверх файла — персональный знак.
class MaterialViewer extends ConsumerStatefulWidget {
  const MaterialViewer({super.key, required this.material});
  final Map<String, dynamic> material;
  @override
  ConsumerState<MaterialViewer> createState() => _MaterialViewerState();
}

class _MaterialViewerState extends ConsumerState<MaterialViewer> {
  late final ScreenProtector _protector = ref.read(screenProtectorProvider);
  late final ApiClient _api = ref.read(apiProvider); // ref в dispose использовать нельзя
  late final Future<_Loaded> _future = _load();
  StreamSubscription<CaptureEvent>? _sub;
  bool _hidden = false;

  int get _id => widget.material['id'] as int;

  @override
  void initState() {
    super.initState();
    _protector.enable();
    _sub = _protector.events.listen((e) {
      if (e == CaptureEvent.captureStarted) setState(() => _hidden = true);
      if (e == CaptureEvent.captureStopped) setState(() => _hidden = false);
      if (e != CaptureEvent.captureStopped) {
        // Сообщаем серверу: попытка фиксируется в журнале доступа.
        _api.post('/library/materials/$_id/events', {'action': e == CaptureEvent.screenshot ? 'screenshot_detected' : 'capture_detected'}).catchError((_) => <String, dynamic>{});
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _protector.disable();
    _api.post('/library/materials/$_id/events', {'action': 'closed'}).catchError((_) => <String, dynamic>{});
    super.dispose();
  }

  Future<_Loaded> _load() async {
    final off = ref.read(offlineMaterialsProvider);
    final isVideo = widget.material['type'] == 'video' || widget.material['type'] == 'audio';
    try {
      final g = await _api.post('/library/materials/$_id/access');
      final wm = g['watermark'] as Map;
      if (widget.material['type'] == 'text') {
        return _Loaded(Uint8List.fromList(utf8.encode((g['body'] as String?) ?? '')), wm['text'] as String, (wm['opacity'] as num).toDouble());
      }
      final text = wm['text'] as String;
      final opacity = (wm['opacity'] as num).toDouble();
      // Видео не скачивается целиком: плеер читает его частями по ссылке.
      if (isVideo) return _Loaded(Uint8List(0), text, opacity, url: g['url'] as String);
      final bytes = Uint8List.fromList((await _api.dio.get<List<int>>(g['url'] as String, options: Options(responseType: ResponseType.bytes))).data!);
      final o = g['offline'];
      if (!kIsWeb && o is Map && o['allowed'] == true && o['ttl_days'] is int && !await ref.read(deviceIntegrityProvider).compromised()) {
        await off.save(_id, bytes, ttlDays: o['ttl_days'] as int, text: text, opacity: opacity);
        ref.invalidate(offlineIdsProvider);
      }
      return _Loaded(bytes, text, opacity);
    } on ApiException catch (e) {
      if (!e.isNetwork) {
        // Доступ закрыт или материал снят с публикации — сохранённая копия тоже больше не нужна.
        if (e.status == 403 || e.status == 404) await off.remove(_id);
        rethrow;
      }
      return _fromOffline(off);
    } on DioException catch (e) {
      // Сервер відповів (напр. 404: файлу немає), це не «немає зʼєднання».
      final st = e.response?.statusCode;
      if (st != null) throw ApiException(st, 'file.unavailable');
      return _fromOffline(off);
    }
  }

  Future<_Loaded> _fromOffline(OfflineMaterials off) async {
    final c = await off.load(_id);
    if (c == null) throw const _NoOfflineCopy();
    return _Loaded(c.bytes, c.watermarkText, c.watermarkOpacity);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = widget.material;
    return Scaffold(
      appBar: AppBar(title: Text(m['title'] as String)),
      body: FutureBuilder<_Loaded>(
        future: _future,
        builder: (c, snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (snap.hasError) {
            final err = snap.error;
            if (err is _NoOfflineCopy) {
              return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.materialNoOfflineCopy, key: const Key('no-offline-copy'), textAlign: TextAlign.center)));
            }
            final offline = err is! ApiException || err.isNetwork;
            return Center(child: Text(offline ? l.networkError : l.materialUnavailable));
          }
          final d = snap.data!;
          if (_hidden) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.captureBlocked, textAlign: TextAlign.center)));
          final body = switch (m['type']) {
            'image' || 'gif' => ImageView(bytes: d.bytes), // сервер уже нанёс знак на изображение
            'pdf' => ref.read(pdfViewBuilderProvider)(d.bytes, 'material-$_id.pdf'),
            'interactive' => ref.read(interactiveViewBuilderProvider)(utf8.decode(d.bytes)),
            'video' || 'audio' => ref.read(videoViewBuilderProvider)(d.url!, 'material-$_id'),
            'text' => SingleChildScrollView(key: const Key('text-material'), padding: const EdgeInsets.all(16), child: Text(utf8.decode(d.bytes), style: Theme.of(context).textTheme.bodyLarge)),
            _ => Center(child: Text(l.unsupportedType)),
          };
          return Stack(children: [
            Positioned.fill(child: body),
            // Для PDF знак накладывается всегда: если сервер не смог проштамповать файл (X-Watermarked: client), защита остаётся.
            Positioned.fill(child: IgnorePointer(child: DriftingWatermark(text: d.text, opacity: d.opacity))),
          ]);
        },
      ),
    );
  }
}

/// Мережі немає, а копії для перегляду без мережі в цього матеріалу теж немає.
class _NoOfflineCopy implements Exception {
  const _NoOfflineCopy();
}

class _Loaded {
  _Loaded(this.bytes, this.text, this.opacity, {this.url});
  final String? url;
  final Uint8List bytes;
  final String text;
  final double opacity;
}

/// Водяний знак, що повільно зміщується (ТЗ 09 §4.1): фото екрана в різні моменти не збігається знаком у тому самому місці,
/// тож його не вирізати однією маскою. Якщо в системі ввімкнено «зменшити рух», знак нерухомий.
class DriftingWatermark extends StatefulWidget {
  const DriftingWatermark({super.key, required this.text, required this.opacity});
  final String text;
  final double opacity;

  @override
  State<DriftingWatermark> createState() => _DriftingWatermarkState();
}

class _DriftingWatermarkState extends State<DriftingWatermark> {
  Timer? _timer;
  Offset _shift = Offset.zero;

  /// Крок зсуву раз на секунду, пікселів: плитка повертається на місце за кілька хвилин.
  static const _step = Offset(2, 1.5);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    _timer = null;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _shift += _step));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(key: const Key('watermark'), painter: WatermarkPainter(widget.text, widget.opacity, _shift));
}

/// Діагональна плитка з іменем читача поверх вмісту (для відео й PDF, які сервер не зміг проштампувати).
class WatermarkPainter extends CustomPainter {
  WatermarkPainter(this.text, this.opacity, [this.shift = Offset.zero]);
  final String text;
  final double opacity;

  /// Зсув сітки; береться за модулем кроку плитки, тож малюнок періодичний і без стрибків.
  final Offset shift;

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: Color.fromRGBO(200, 200, 200, opacity * 2), fontSize: 14)),
      textDirection: TextDirection.ltr,
    )..layout();
    final stepX = tp.width + 50, stepY = tp.height + 70;
    canvas.save();
    canvas.rotate(-0.5);
    canvas.translate(shift.dx % stepX, shift.dy % stepY);
    for (double y = -size.width - stepY; y < size.height + size.width; y += stepY) {
      for (double x = -size.width - stepX; x < size.width * 2; x += stepX) {
        tp.paint(canvas, Offset(x, y));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WatermarkPainter old) => old.text != text || old.opacity != opacity || old.shift != shift;
}
