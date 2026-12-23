import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api.dart' show ApiException, apiRetry;
import '../../core/atlas_offline.dart';
import '../../core/bootstrap.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../core/retry_view.dart';
import '../../core/queued_notice.dart';
import '../../l10n/app_localizations.dart';
import 'atlas_map_screen.dart' show atlas2dEnabled;
import '../../core/disclaimer.dart';

export '../../core/theme.dart' show elementColor, parseHexColor;

String _lang(Ref ref) => ref.watch(localeProvider).languageCode;

/// Онлайн-відповідь; без мережі — з офлайн-копії атласу (якщо вона є), інакше помилка мережі, як і раніше.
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

final meridiansProvider = FutureProvider.autoDispose((ref) => _orOffline(ref, () => ref.watch(apiProvider).getList('/atlas/meridians?lang=${_lang(ref)}'), (o, lang) => o.meridians(lang)));

/// Точки меридиана или результат поиска (пустой запрос и меридиан — пустой список не запрашивается).
final categoriesProvider = FutureProvider.autoDispose((ref) => _orOffline(ref, () => ref.watch(apiProvider).getList('/atlas/categories?lang=${_lang(ref)}'), (o, lang) => o.categories(lang)));
final favoritesProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/me/atlas/favorites?lang=${_lang(ref)}'));

/// Картинка точки: байты с авторизацией (публичных ссылок нет); без сети берётся из офлайн-копии атласа.
final pointImageProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, url) async {
  final api = ref.watch(apiProvider);
  try {
    final r = await api.dio.get<List<int>>(url, options: Options(responseType: ResponseType.bytes));
    return Uint8List.fromList(r.data!);
  } on DioException {
    final id = int.tryParse(url.split('/').last);
    final local = id == null ? null : await ref.read(atlasOfflineProvider).image(id);
    if (local == null) rethrow;
    return local;
  }
});

/// Ділянки тіла, для яких в атласі є точки (порожньо — фільтр не показується).
final areasProvider = FutureProvider.autoDispose((ref) => _orOffline(ref, () => ref.watch(apiProvider).getList('/atlas/areas'), (o, lang) => o.areas(lang)));

String bodyAreaLabel(AppLocalizations l, String code) => switch (code) {
      'head' => l.areaHead,
      'neck' => l.areaNeck,
      'chest' => l.areaChest,
      'abdomen' => l.areaAbdomen,
      'back' => l.areaBack,
      'arm' => l.areaArm,
      'hand' => l.areaHand,
      'leg' => l.areaLeg,
      'foot' => l.areaFoot,
      _ => code,
    };

final pointsProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, ({String? meridian, String q, String? category, String? area})>((ref, f) {
  final params = <String, String>{'lang': _lang(ref), if (f.meridian != null) 'meridian': f.meridian!, if (f.q.trim().isNotEmpty) 'q': f.q.trim(), if (f.category != null) 'category': f.category!, if (f.area != null) 'area': f.area!};
  // Сервер віддає точки сторінками по 200: дочитуємо наступні (до 10 сторінок), поки сторінка повна.
  Future<List<Map<String, dynamic>>> pages() async {
    final api = ref.watch(apiProvider);
    final all = <Map<String, dynamic>>[];
    for (var page = 1; page <= 10; page++) {
      final rows = await api.getList('/atlas/points?${Uri(queryParameters: {...params, if (page > 1) 'page': '$page'}).query}');
      all.addAll(rows);
      if (rows.length < 200) break;
    }
    return all;
  }

  return _orOffline(ref, pages, (o, lang) => o.points(lang, meridian: f.meridian, category: f.category, area: f.area, q: f.q));
});

final pointProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>(
    (ref, code) => _orOffline(ref, () => ref.watch(apiProvider).getMap('/atlas/points/${Uri.encodeComponent(code)}?lang=${_lang(ref)}'), (o, lang) => o.point(lang, code)),
    retry: apiRetry);



class AtlasScreen extends ConsumerStatefulWidget {
  const AtlasScreen({super.key, this.meridian});
  final String? meridian;
  @override
  ConsumerState<AtlasScreen> createState() => _AtlasScreenState();
}

class _AtlasScreenState extends ConsumerState<AtlasScreen> {
  final _q = TextEditingController();
  String _query = '';
  String? _category;
  String? _area;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? disclaimerOnce(context) : null);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final showPoints = widget.meridian != null || _query.trim().isNotEmpty || _category != null || _area != null;
    final areas = ref.watch(areasProvider).asData?.value ?? const <Map<String, dynamic>>[];
    final cats = ref.watch(categoriesProvider).asData?.value ?? const <Map<String, dynamic>>[];
    return Scaffold(
      appBar: AppBar(title: Text(widget.meridian ?? l.atlasTitle), actions: [if (atlas2dEnabled(ref.watch(bootstrapProvider).asData?.value ?? Bootstrap.empty)) IconButton(key: const Key('atlas-maps'), tooltip: l.atlasMaps, icon: const Icon(Icons.accessibility_new), onPressed: () => context.push('/atlas/maps')), IconButton(key: const Key('atlas-offline'), tooltip: l.atlasOffline, icon: const Icon(Icons.download_for_offline_outlined), onPressed: () => context.push('/atlas/offline')), IconButton(key: const Key('atlas-favorites'), tooltip: l.atlasFavorites, icon: const Icon(Icons.star_outline), onPressed: () => context.push('/atlas/favorites'))]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            key: const Key('atlas-search'),
            controller: _q,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.atlasSearchHint),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        if (cats.isNotEmpty)
          SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(key: const Key('cat:all'), label: Text(l.atlasAllCategories), selected: _category == null, onSelected: (_) => setState(() => _category = null))),
              for (final c in cats)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(key: Key('cat:${c['code']}'), label: Text('${c['name'] ?? c['code']}'), selected: _category == c['code'], onSelected: (v) => setState(() => _category = v ? c['code'] as String : null)),
                ),
            ]),
          ),
        if (areas.isNotEmpty)
          SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(key: const Key('area:all'), label: Text(l.atlasAllAreas), selected: _area == null, onSelected: (_) => setState(() => _area = null))),
              for (final a in areas)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(key: Key('area:${a['code']}'), label: Text(bodyAreaLabel(l, '${a['code']}')), selected: _area == a['code'], onSelected: (v) => setState(() => _area = v ? a['code'] as String : null)),
                ),
            ]),
          ),
        Expanded(child: showPoints ? _Points(meridian: widget.meridian, q: _query, category: _category, area: _area) : const _Meridians()),
      ]),
    );
  }
}

class _Meridians extends ConsumerWidget {
  const _Meridians();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref.watch(meridiansProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(meridiansProvider)),
          data: (items) => items.isEmpty
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.atlasEmpty, key: const Key('atlas-empty'), textAlign: TextAlign.center)))
              : RefreshIndicator(onRefresh: () async => ref.invalidate(meridiansProvider), child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
                  for (final m in items)
                    ListTile(
                      key: Key('meridian:${m['code']}'),
                      leading: ElementDot(key: Key('el:${m['code']}'), color: elementColor(m['element'] as String?, m['element_color'])),
                      title: Text('${m['code']} · ${m['name']}'),
                      subtitle: Text([if (m['kind'] == 'extraordinary') l.vesselExtraordinary, l.atlasPointsCount(m['points'] as int? ?? 0)].join(' · ')),
                      onTap: () => context.push('/atlas/meridian/${m['code']}'),
                    ),
                ])),
        );
  }
}

class _Points extends ConsumerWidget {
  const _Points({required this.meridian, required this.q, this.category, this.area});
  final String? meridian;
  final String q;
  final String? category;
  final String? area;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref.watch(pointsProvider((meridian: meridian, q: q, category: category, area: area))).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(l.networkError)),
          data: (items) => items.isEmpty
              ? Center(child: Text(l.atlasNoResults))
              : RefreshIndicator(onRefresh: () async => ref.invalidate(pointsProvider), child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
                  for (final p in items)
                    ListTile(
                      key: Key('point:${p['code']}'),
                      title: Text('${p['code']}  ${p['name'] ?? p['pinyin'] ?? ''}'),
                      subtitle: Text([p['pinyin'], p['hanzi']].whereType<String>().join(' · ')),
                      onTap: () => context.push('/atlas/point/${p['code']}'),
                    ),
                ])),
        );
  }
}

class PointScreen extends ConsumerWidget {
  const PointScreen({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fav = ref.watch(pointProvider(code)).asData?.value['favorite'] as Map?;
    return Scaffold(
      appBar: AppBar(title: Text(code), actions: [
        if (ref.watch(pointProvider(code)).hasValue)
          IconButton(
            key: const Key('fav-toggle'),
            tooltip: fav == null ? l.favoriteAdd : l.favoriteRemove,
            icon: Icon(fav == null ? Icons.star_outline : Icons.star, color: fav == null ? null : Theme.of(context).colorScheme.primary),
            onPressed: () => _toggle(context, ref, fav != null),
          ),
      ]),
      body: ref.watch(pointProvider(code)).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: e is ApiException && e.status == 404
                  ? Text(l.pointMissing, key: const Key('point-missing'))
                  : Text(l.networkError),
            ),
            data: (p) {
              final sections = <(String, String?)>[
                (l.pointLocation, p['location'] as String?),
                (l.pointLandmarks, p['landmarks'] as String?),
                (l.pointMethod, p['method'] as String?),
                (l.pointFunctions, p['functions'] as String?),
                (l.pointIndications, p['indications'] as String?),
                (l.pointCautions, p['cautions'] as String?),
              ];
              return ListView(padding: const EdgeInsets.all(16), children: [
                Text('${p['name'] ?? ''}', style: Theme.of(context).textTheme.headlineSmall),
                Text([p['pinyin'], p['hanzi']].whereType<String>().join(' · ')),
                if (p['element'] is String) Padding(padding: const EdgeInsets.only(top: 8), child: Align(alignment: Alignment.centerLeft, child: ElementChip(element: p['element'] as String, serverColor: p['element_color']))),
                if ((p['translation'] as String?)?.isNotEmpty ?? false) Text(p['translation'] as String, key: const Key('point-translation'), style: const TextStyle(fontStyle: FontStyle.italic)),
                if ((p['categories'] as List?)?.isNotEmpty ?? false)
                  Padding(padding: const EdgeInsets.only(top: 8), child: Wrap(spacing: 6, children: [for (final c in (p['categories'] as List).cast<Map>()) Chip(key: Key('pcat:${c['code']}'), label: Text('${c['name'] ?? c['code']}'))])),
                const SizedBox(height: 12),
                for (final img in ((p['images'] as List?) ?? const []).cast<Map>()) _PointImage(url: img['url'] as String, caption: img['caption'] as String?, credit: _credit(img)),
                if (p['favorite'] != null) _NoteCard(note: (p['favorite'] as Map)['note'] as String?, onEdit: () => _editNote(context, ref, (p['favorite'] as Map)['note'] as String?)),
                for (final s in sections)
                  if (s.$2 != null && s.$2!.isNotEmpty) ...[
                    Text(s.$1, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
                    Padding(padding: const EdgeInsets.only(bottom: 12, top: 4), child: Text(s.$2!)),
                  ],
                if ((p['related'] as List?)?.isNotEmpty ?? false) ...[
                  Text(l.pointRelated, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 12),
                    child: Wrap(spacing: 6, runSpacing: 4, children: [
                      for (final r in (p['related'] as List).cast<Map>())
                        ActionChip(key: Key('related:${r['code']}'), label: Text('${r['code']}${r['name'] != null ? ' · ${r['name']}' : ''}'), onPressed: () => context.push('/atlas/point/${r['code']}')),
                    ]),
                  ),
                ],
                if ((p['videos'] as List?)?.isNotEmpty ?? false) ...[
                  Text(l.pointVideos, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
                  for (final v in (p['videos'] as List).cast<Map>())
                    ListTile(
                      key: Key('pvideo:${v['url']}'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.play_circle_outline),
                      title: Text((v['caption'] as String?) ?? (v['url'] as String)),
                      onTap: () => launchUrl(Uri.parse(v['url'] as String), mode: LaunchMode.externalApplication),
                    ),
                ],
              ]);
            },
          ),
    );
  }
}

extension on PointScreen {
  /// Обране й нотатка: без мережі стають у чергу, а збережена картка точки одразу показує зміну.
  Future<void> _favorite(BuildContext context, WidgetRef ref, Map<String, dynamic>? favorite, {Map<String, dynamic>? body}) async {
    final api = ref.read(apiProvider);
    final path = '/me/atlas/favorites/${Uri.encodeComponent(code)}';
    final sent = await api.sendOrQueue(favorite == null ? 'DELETE' : 'PUT', path, body: favorite == null ? null : body);
    if (!sent) {
      if (context.mounted) showQueued(context);
      await api.patchCache('/atlas/points/${Uri.encodeComponent(code)}?lang=${ref.read(localeProvider).languageCode}', (json) => json['favorite'] = favorite);
    }
    ref.invalidate(pointProvider(code));
    ref.invalidate(favoritesProvider);
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool isFav) => _favorite(context, ref, isFav ? null : <String, dynamic>{'note': null}, body: const {});

  Future<void> _editNote(BuildContext context, WidgetRef ref, String? current) async {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: current ?? '');
    final saved = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.favoriteNote),
        content: TextField(key: const Key('note-field'), controller: ctrl, maxLines: 6, maxLength: 2000, decoration: InputDecoration(helperText: l.favoriteNoteHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
          FilledButton(key: const Key('note-save'), onPressed: () => Navigator.pop(c, ctrl.text), child: Text(l.save)),
        ],
      ),
    );
    if (saved == null || !context.mounted) return;
    await _favorite(context, ref, {'note': saved}, body: {'note': saved});
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.onEdit});
  final String? note;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: ListTile(key: const Key('note-card'), leading: const Icon(Icons.edit_note), title: Text(l.favoriteNote), subtitle: note == null || note!.isEmpty ? null : Text(note!), onTap: onEdit),
    );
  }
}

/// «Автор · джерело · права» під зображенням.
String? _credit(Map m) {
  final t = [m['author'], m['source'], m['rights']].whereType<String>().where((e) => e.trim().isNotEmpty).join(' · ');
  return t.isEmpty ? null : t;
}

class _PointImage extends ConsumerWidget {
  const _PointImage({required this.url, this.caption, this.credit});
  final String url;
  final String? caption;
  final String? credit;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ref.watch(pointImageProvider(url)).when(
              loading: () => const SizedBox(height: 120, child: Center(child: CircularProgressIndicator())),
              error: (_, _) => const SizedBox(height: 60, child: Center(child: Icon(Icons.broken_image_outlined))),
              data: (b) => ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(b, key: Key('img:$url'), fit: BoxFit.contain, errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined))),
            ),
        if (caption != null && caption!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(caption!, style: Theme.of(context).textTheme.bodySmall)),
        if (credit != null) Text(credit!, key: const Key('img-credit'), style: Theme.of(context).textTheme.labelSmall),
      ]),
    );
  }
}

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.atlasFavorites)),
      body: ref.watch(favoritesProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(favoritesProvider)),
            data: (items) => items.isEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.atlasFavoritesEmpty, key: const Key('fav-empty'), textAlign: TextAlign.center)))
                : ListView(children: [
                    for (final p in items)
                      ListTile(
                        key: Key('fav:${p['code']}'),
                        title: Text('${p['code']}  ${p['name'] ?? p['pinyin'] ?? ''}'),
                        subtitle: (p['note'] as String?) == null ? null : Text(p['note'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
                        onTap: () => context.push('/atlas/point/${p['code']}').then((_) => ref.invalidate(favoritesProvider)),
                      ),
                  ]),
          ),
    );
  }
}

/// Назва елемента мовою інтерфейсу.
String elementName(AppLocalizations l, String e) => switch (e) {
      'wood' => l.elementWood,
      'fire' => l.elementFire,
      'earth' => l.elementEarth,
      'metal' => l.elementMetal,
      'water' => l.elementWater,
      _ => e,
    };

/// Чіп елемента в кольорах п'яти первоелементів (не бренду).
class ElementChip extends StatelessWidget {
  const ElementChip({super.key, required this.element, this.serverColor});
  final String element;
  final Object? serverColor;
  @override
  Widget build(BuildContext context) {
    final c = parseHexColor(serverColor) ?? ElementColors.of(context).byCode(element);
    final edge = ElementColors.edgeFor(c, Theme.of(context).brightness);
    return Container(
      key: Key('element-chip:$element'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(14), border: edge == null ? null : Border.all(color: edge, width: 1.5)),
      child: Text(elementName(AppLocalizations.of(context), element), style: TextStyle(color: ElementColors.onColor(c), fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}
