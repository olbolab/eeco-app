import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart' show ApiException;
import '../../core/atlas_offline.dart';
import '../../core/bootstrap.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

/// 2D-атлас (етап 3): карти зі зображенням і розміткою. Модуль `atlas2d` вимкнено за замовчуванням;
/// вміст (зображення, точки, підписи) постачає коледж, до цього — лише демо-карти з позначкою.

/// Чи показувати вхід у 2D-карти: модуль увімкнено або у «превʼю».
bool atlas2dEnabled(Bootstrap b) => b.stateOf('atlas2d') != 'off';

String _lang(Ref ref) => ref.watch(localeProvider).languageCode;

/// Онлайн-відповідь; без мережі — з офлайн-копії атласу.
Future<T> _orOffline<T>(Ref ref, Future<T> Function() online, Future<T?> Function(AtlasOffline off, String lang) offline) async {
  final lang = _lang(ref);
  try {
    return await online();
  } on ApiException catch (e) {
    if (!e.isNetwork) rethrow;
    final local = await offline(ref.read(atlasOfflineProvider), lang);
    if (local == null) rethrow;
    return local;
  }
}

final atlasMapsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) => _orOffline(
      ref,
      () => ref.watch(apiProvider).getList('/atlas/maps?lang=${_lang(ref)}'),
      (o, lang) async => (await o.maps(lang))?.map((m) => {...m, 'marks_count': (m['marks'] as List?)?.length ?? 0}).toList(),
    ));

final atlasMapProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, code) => _orOffline(
      ref,
      () => ref.watch(apiProvider).getMap('/atlas/maps/${Uri.encodeComponent(code)}?lang=${_lang(ref)}'),
      (o, lang) => o.map(lang, code),
    ));

/// Файл карти: байти з авторизацією; без мережі — з офлайн-копії.
final atlasMapImageProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, code) async {
  try {
    final r = await ref.watch(apiProvider).dio.get<List<int>>('/atlas/maps/${Uri.encodeComponent(code)}/image', options: Options(responseType: ResponseType.bytes));
    return Uint8List.fromList(r.data!);
  } on DioException {
    final local = await ref.read(atlasOfflineProvider).mapImage(code);
    if (local == null) rethrow;
    return local;
  }
});

class AtlasMapsScreen extends ConsumerWidget {
  const AtlasMapsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.atlasMaps)),
      body: ref.watch(atlasMapsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: FilledButton(onPressed: () => ref.invalidate(atlasMapsProvider), child: Text(l.retry))),
            data: (items) => items.isEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.atlasMapsEmpty, key: const Key('maps-empty'), textAlign: TextAlign.center)))
                : ListView(children: [
                    for (final m in items)
                      ListTile(
                        key: Key('map:${m['code']}'),
                        leading: const Icon(Icons.accessibility_new),
                        title: Text('${m['title'] ?? m['code']}'),
                        subtitle: Text([if (m['demo'] == true) l.atlasMapDemo, l.atlasMapMarksCount(m['marks_count'] as int? ?? 0)].join(' · ')),
                        onTap: () => context.push('/atlas/maps/${m['code']}'),
                      ),
                  ]),
          ),
    );
  }
}

/// Перегляд карти: зум і панорамування, позначки; тап по точці чи області відкриває картку точки атласу.
class AtlasMapScreen extends ConsumerStatefulWidget {
  const AtlasMapScreen({super.key, required this.code});
  final String code;
  @override
  ConsumerState<AtlasMapScreen> createState() => _AtlasMapScreenState();
}

class _AtlasMapScreenState extends ConsumerState<AtlasMapScreen> {
  final _ctrl = TransformationController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final map = ref.watch(atlasMapProvider(widget.code));
    final img = ref.watch(atlasMapImageProvider(widget.code));
    return Scaffold(
      appBar: AppBar(title: Text(map.asData?.value['title'] as String? ?? widget.code), actions: [
        IconButton(key: const Key('map-reset'), tooltip: l.atlasMapResetZoom, icon: const Icon(Icons.zoom_out_map), onPressed: () => _ctrl.value = Matrix4.identity()),
      ]),
      body: map.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: FilledButton(onPressed: () => ref.invalidate(atlasMapProvider(widget.code)), child: Text(l.retry))),
        data: (m) => Column(children: [
          if (m['demo'] == true) Container(key: const Key('map-demo'), width: double.infinity, color: Colors.amber.shade200, padding: const EdgeInsets.all(8), child: Text(l.atlasMapDemoNotice, style: const TextStyle(color: Colors.black87), textAlign: TextAlign.center)),
          Expanded(
            child: img.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l.networkError)),
              data: (bytes) => _Viewer(bytes: bytes, map: m, controller: _ctrl, onOpen: _open),
            ),
          ),
          _Credits(map: m),
        ]),
      ),
    );
  }

  void _open(Map<String, dynamic> mark) {
    final point = mark['point'] as String?;
    if (point != null) {
      context.push('/atlas/point/$point');
    } else if ((mark['label'] as String?) != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mark['label'] as String)));
    }
  }
}

class _Credits extends StatelessWidget {
  const _Credits({required this.map});
  final Map<String, dynamic> map;
  @override
  Widget build(BuildContext context) {
    final parts = [map['author'], map['source'], map['rights']].whereType<String>().where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.all(8), child: Text(parts.join(' · '), key: const Key('map-credits'), style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center));
  }
}

/// Точка в багатокутнику (метод променя). Координати нормовані 0..1.
bool pointInPolygon(double x, double y, List<List<double>> poly) {
  var inside = false;
  for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    final xi = poly[i][0], yi = poly[i][1], xj = poly[j][0], yj = poly[j][1];
    if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) inside = !inside;
  }
  return inside;
}

List<List<double>> _shape(Map<String, dynamic> mark) => [for (final v in (mark['shape'] as List?) ?? const []) [for (final c in v as List) (c as num).toDouble()]];

class _Viewer extends StatelessWidget {
  const _Viewer({required this.bytes, required this.map, required this.controller, required this.onOpen});
  final Uint8List bytes;
  final Map<String, dynamic> map;
  final TransformationController controller;
  final void Function(Map<String, dynamic> mark) onOpen;

  @override
  Widget build(BuildContext context) {
    final w = (map['width'] as num?)?.toDouble() ?? 0, h = (map['height'] as num?)?.toDouble() ?? 0;
    final ratio = w > 0 && h > 0 ? w / h : 1.0;
    final marks = [for (final m in (map['marks'] as List?) ?? const []) Map<String, dynamic>.from(m as Map)];
    final areas = marks.where((m) => m['kind'] == 'area').toList();
    final markers = marks.where((m) => m['kind'] != 'area').toList();
    final color = Theme.of(context).colorScheme.primary;
    return InteractiveViewer(
      key: const Key('map-viewer'),
      transformationController: controller,
      minScale: 1,
      maxScale: 8,
      child: Center(
        child: AspectRatio(
          aspectRatio: ratio,
          child: LayoutBuilder(builder: (context, c) {
            final size = Size(c.maxWidth, c.maxHeight);
            return GestureDetector(
              key: const Key('map-stage'),
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) {
                final x = d.localPosition.dx / size.width, y = d.localPosition.dy / size.height;
                for (final a in areas.reversed) {
                  if (pointInPolygon(x, y, _shape(a))) return onOpen(a);
                }
              },
              child: Stack(children: [
                Positioned.fill(child: Image.memory(bytes, fit: BoxFit.fill, gaplessPlayback: true)),
                Positioned.fill(child: CustomPaint(painter: _AreaPainter([for (final a in areas) _shape(a)], color))),
                for (final a in areas)
                  if ((a['label'] as String?) != null) _Pin(key: Key('area-label:${a['id']}'), size: size, at: _centroid(_shape(a)), controller: controller, child: _LabelChip('${a['label']}')),
                for (final m in markers)
                  _Pin(
                    size: size,
                    at: [(m['x'] as num).toDouble(), (m['y'] as num).toDouble()],
                    controller: controller,
                    child: m['kind'] == 'label'
                        ? GestureDetector(key: Key('mark:${m['id']}'), onTap: () => onOpen(m), child: _LabelChip('${m['label'] ?? ''}'))
                        : GestureDetector(
                            key: Key('mark:${m['id']}'),
                            onTap: () => onOpen(m),
                            child: Container(width: 28, height: 28, alignment: Alignment.center, color: Colors.transparent, child: Container(width: 14, height: 14, decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
                          ),
                  ),
              ]),
            );
          }),
        ),
      ),
    );
  }

  static List<double> _centroid(List<List<double>> p) => [p.fold(0.0, (s, v) => s + v[0]) / p.length, p.fold(0.0, (s, v) => s + v[1]) / p.length];
}

/// Елемент поверх карти: розмір на екрані не росте разом із зумом.
class _Pin extends StatelessWidget {
  const _Pin({super.key, required this.size, required this.at, required this.controller, required this.child});
  final Size size;
  final List<double> at;
  final TransformationController controller;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: at[0] * size.width,
      top: at[1] * size.height,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: AnimatedBuilder(animation: controller, builder: (_, c) => Transform.scale(scale: 1 / controller.value.getMaxScaleOnAxis(), child: c), child: child),
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: .65), borderRadius: BorderRadius.circular(4)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11)),
      );
}

class _AreaPainter extends CustomPainter {
  _AreaPainter(this.shapes, this.color);
  final List<List<List<double>>> shapes;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color.withValues(alpha: .25);
    final line = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.5;
    for (final s in shapes) {
      if (s.length < 3) continue;
      final path = Path()..moveTo(s[0][0] * size.width, s[0][1] * size.height);
      for (final v in s.skip(1)) {
        path.lineTo(v[0] * size.width, v[1] * size.height);
      }
      path.close();
      canvas.drawPath(path, fill);
      canvas.drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(_AreaPainter old) => old.shapes != shapes || old.color != color;
}
