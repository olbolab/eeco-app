import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/offline_materials.dart';
import '../../core/screen_protector.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import 'interactive_view.dart';
import 'video_view.dart';

/// Материалы с действующей офлайн-копией.
final offlineIdsProvider = FutureProvider.autoDispose<Set<int>>((ref) => ref.watch(offlineMaterialsProvider).available());

final libraryProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String?>(
    (ref, category) => ref.watch(apiProvider).getList(category == null ? '/library/materials' : '/library/materials?category=$category'));

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key, this.category, this.title});
  final String? category;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(libraryProvider(category));
    final offline = ref.watch(offlineIdsProvider).asData?.value ?? const <int>{};
    return Scaffold(
      appBar: AppBar(title: Text(title ?? l.tabMaterials)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: FilledButton(onPressed: () => ref.invalidate(libraryProvider(category)), child: Text(l.retry))),
        data: (items) => items.isEmpty
            ? Center(child: Text(l.empty))
            : ListView(children: [
                for (final m in items)
                  ListTile(
                    leading: Icon(m['locked'] == true ? Icons.lock_outline : switch (m['type']) { 'audio' => Icons.headphones_outlined, 'video' => Icons.play_circle_outline, 'image' || 'gif' => Icons.image_outlined, 'interactive' => Icons.touch_app_outlined, _ => Icons.description_outlined }),
                    trailing: offline.contains(m['id']) ? const Icon(Icons.download_done, key: Key('offline-mark')) : null,
                    title: Text(m['title'] as String),
                    subtitle: m['locked'] == true ? Text(_reason(l, m)) : Text(m['type'] as String),
                    onTap: m['locked'] == true ? null : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MaterialViewer(material: m))),
                  ),
              ]),
      ),
    );
  }

  String _reason(AppLocalizations l, Map<String, dynamic> m) {
    final meta = m['lock_meta'];
    final level = meta is Map ? meta['min_level'] : null;
    return level is int ? l.lockedLevel(level) : l.locked;
  }
}

/// Как показать PDF. В тестах подменяется (pdfrx требует нативную библиотеку).
typedef PdfViewBuilder = Widget Function(Uint8List bytes, String name);
/// Как показать видео по подписанной ссылке (подменяется в тестах).
/// Інтерактивна сторінка (HTML). У тестах підміняється (WebView потребує нативної платформи).
final interactiveViewBuilderProvider = Provider<Widget Function(String html)>((_) => (html) => InteractiveView(html: html));

final videoViewBuilderProvider = Provider<Widget Function(String url)>((_) => (url) => VideoView(url: url));

final pdfViewBuilderProvider = Provider<PdfViewBuilder>((_) => (bytes, name) => PdfViewer.data(bytes, sourceName: name));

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
      final text = wm['text'] as String;
      final opacity = (wm['opacity'] as num).toDouble();
      // Видео не скачивается целиком: плеер читает его частями по ссылке.
      if (isVideo) return _Loaded(Uint8List(0), text, opacity, url: g['url'] as String);
      final bytes = Uint8List.fromList((await _api.dio.get<List<int>>(g['url'] as String, options: Options(responseType: ResponseType.bytes))).data!);
      final o = g['offline'];
      if (o is Map && o['allowed'] == true && o['ttl_days'] is int) {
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
    if (c == null) throw ApiException(0, 'network');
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
            final offline = err is! ApiException || err.isNetwork;
            return Center(child: Text(offline ? l.networkError : l.materialUnavailable));
          }
          final d = snap.data!;
          if (_hidden) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.captureBlocked, textAlign: TextAlign.center)));
          final body = switch (m['type']) {
            'image' || 'gif' => Center(child: Image.memory(d.bytes)), // сервер уже нанёс знак на изображение
            'pdf' => ref.read(pdfViewBuilderProvider)(d.bytes, 'material-$_id.pdf'),
            'interactive' => ref.read(interactiveViewBuilderProvider)(utf8.decode(d.bytes)),
            'video' || 'audio' => ref.read(videoViewBuilderProvider)(d.url!),
            _ => Center(child: Text(l.unsupportedType)), // text и прочие типы
          };
          return Stack(children: [
            Positioned.fill(child: body),
            // Для PDF знак накладывается всегда: если сервер не смог проштамповать файл (X-Watermarked: client), защита остаётся.
            Positioned.fill(child: IgnorePointer(child: CustomPaint(key: const Key('watermark'), painter: WatermarkPainter(d.text, d.opacity)))),
          ]);
        },
      ),
    );
  }
}

class _Loaded {
  _Loaded(this.bytes, this.text, this.opacity, {this.url});
  final String? url;
  final Uint8List bytes;
  final String text;
  final double opacity;
}

/// Диагональная плитка с именем читателя поверх содержимого (для видео и PDF, которые сервер не смог проштамповать).
class WatermarkPainter extends CustomPainter {
  WatermarkPainter(this.text, this.opacity);
  final String text;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: Color.fromRGBO(200, 200, 200, opacity * 2), fontSize: 14)),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.rotate(-0.5);
    for (double y = -size.width; y < size.height + size.width; y += tp.height + 70) {
      for (double x = -size.width; x < size.width * 2; x += tp.width + 50) {
        tp.paint(canvas, Offset(x, y));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WatermarkPainter old) => old.text != text || old.opacity != opacity;
}
