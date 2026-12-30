import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/directions.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import '../library/library_screen.dart';
import '../../core/skeleton.dart';

/// Найкоротший запит, який сервер шукає (ієрогліф — достатньо одного знака, як на сервері).
bool searchQueryOk(String q) {
  final t = q.trim();
  return t.length >= 2 || (t.isNotEmpty && RegExp(r'[\u3400-\u9fff]').hasMatch(t));
}

class SearchGroup {
  const SearchGroup(this.type, this.items);
  final String type;
  final List<Map<String, dynamic>> items;
}

/// Результати глобального пошуку за запитом (сервер сам враховує права, модулі й напрями).
final searchProvider = FutureProvider.autoDispose.family<List<SearchGroup>, String>((ref, q) async {
  final lang = ref.watch(localeProvider).languageCode;
  final res = await ref.watch(apiProvider).getMapFresh(Uri(path: '/search', queryParameters: {'q': q.trim(), 'lang': lang}).toString());
  final dir = directionByCode(ref.watch(directionProvider));
  return [
    for (final g in (res['groups'] as List? ?? const []))
      if (dir == null || dir.features.contains('calculators') || (g as Map)['type'] != 'calculators')
        SearchGroup((g as Map)['type'] as String, [for (final i in (g['items'] as List)) Map<String, dynamic>.from(i as Map)]),
  ];
});

const _icons = <String, IconData>{
  'seminars': Icons.event,
  'library': Icons.menu_book,
  'atlas': Icons.place_outlined,
  'news': Icons.newspaper,
  'calculators': Icons.calculate,
  'courses': Icons.play_lesson_outlined,
};

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  String _q = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _q = v);
    });
  }

  String _groupTitle(AppLocalizations l, String type) => switch (type) {
        'seminars' => l.tileSchedule,
        'library' => l.tileLibrary,
        'atlas' => l.tileAtlas,
        'news' => l.tileNews,
        'calculators' => l.tileCalculators,
        _ => l.tileCourses,
      };

  void _open(String type, Map<String, dynamic> i) {
    switch (type) {
      case 'seminars':
        context.push('/seminars/${i['id']}');
      case 'library':
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MaterialViewer(material: {'id': i['id'], 'title': i['title'], 'type': i['type'], 'favorite': false})));
      case 'atlas':
        context.push('/atlas/point/${i['code']}');
      case 'news':
        context.push('/news/${i['id']}');
      case 'calculators':
        context.push('/calculators/${i['code']}');
      case 'courses':
        context.push('/courses/${i['id']}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ok = searchQueryOk(_q);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const Key('global-search'),
          controller: _ctrl,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(hintText: l.searchHint, border: InputBorder.none),
          onChanged: _onChanged,
          onSubmitted: (v) {
            _debounce?.cancel();
            setState(() => _q = v);
          },
        ),
        actions: [
          if (_ctrl.text.isNotEmpty)
            IconButton(
              key: const Key('global-search-clear'),
              tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
              icon: const Icon(Icons.clear),
              onPressed: () {
                _ctrl.clear();
                setState(() => _q = '');
              },
            ),
        ],
      ),
      body: !ok
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.searchMinChars, textAlign: TextAlign.center)))
          : ref.watch(searchProvider(_q)).when(
                loading: () => const SkeletonList(),
                error: (e, _) => Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(l.searchFailed, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: () => ref.invalidate(searchProvider(_q)), child: Text(l.retry)),
                  ]),
                ),
                data: (groups) => groups.isEmpty
                    ? Center(key: const Key('search-empty'), child: Text(l.searchEmpty))
                    : ListView(children: [
                        for (final g in groups) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                            child: Text(_groupTitle(l, g.type), key: Key('search-group-${g.type}'), style: Theme.of(context).textTheme.titleSmall),
                          ),
                          for (final i in g.items)
                            ListTile(
                              key: Key('search-${g.type}-${i['id'] ?? i['code']}'),
                              leading: Icon(_icons[g.type]),
                              title: Text((i['title'] as String?) ?? ''),
                              subtitle: (i['subtitle'] as String?)?.isNotEmpty == true ? Text(i['subtitle'] as String, maxLines: 1, overflow: TextOverflow.ellipsis) : null,
                              trailing: i['locked'] == true ? const Icon(Icons.lock_outline) : null,
                              onTap: i['locked'] == true ? null : () => _open(g.type, i),
                            ),
                        ],
                      ]),
              ),
    );
  }
}
