import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

/// Ключ збереженої сторінки читання для файлу [name].
@visibleForTesting
String pdfPageKey(String name) => 'pdf.page.$name';

/// Ключ нічного режиму (спільний для всіх PDF).
@visibleForTesting
const pdfNightKey = 'pdf.night';

/// Інверсія кольорів: біла сторінка стає темною, текст — світлим.
const _invert = ColorFilter.matrix(<double>[
  -1, 0, 0, 0, 255, //
  0, -1, 0, 0, 255,
  0, 0, -1, 0, 255,
  0, 0, 0, 1, 0,
]);

/// Читалка PDF: зміст (закладки файлу), нічний режим і пам'ять сторінки.
/// Файл лишається тільки в пам'яті; збережено лише номер сторінки й перемикач режиму.
class PdfReader extends StatefulWidget {
  const PdfReader({super.key, required this.bytes, required this.name});
  final Uint8List bytes;
  final String name;
  @override
  State<PdfReader> createState() => _PdfReaderState();
}

class _PdfReaderState extends State<PdfReader> {
  final PdfViewerController _ctrl = PdfViewerController();
  late final PdfTextSearcher _search = PdfTextSearcher(_ctrl)..addListener(_onSearch);
  final TextEditingController _query = TextEditingController();
  bool _searching = false;
  late final Future<(int, bool)> _prefs = _loadPrefs();
  List<PdfOutlineNode> _outline = const [];
  bool _night = false;
  int? _page;
  int _count = 0;

  Future<(int, bool)> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    final night = p.getBool(pdfNightKey) ?? false;
    _night = night;
    return (p.getInt(pdfPageKey(widget.name)) ?? 1, night);
  }

  Future<void> _savePage(int? n) async {
    if (n == null) return;
    setState(() => _page = n);
    (await SharedPreferences.getInstance()).setInt(pdfPageKey(widget.name), n);
  }

  void _onSearch() {
    if (mounted) setState(() {});
  }

  void _runSearch(String q) {
    if (q.trim().isEmpty) {
      _search.resetTextSearch();
    } else {
      _search.startTextSearch(q.trim(), caseInsensitive: true);
    }
  }

  void _closeSearch() {
    _query.clear();
    _search.resetTextSearch();
    setState(() => _searching = false);
  }

  @override
  void dispose() {
    _search.dispose();
    _query.dispose();
    super.dispose();
  }

  Future<void> _toggleNight() async {
    setState(() => _night = !_night);
    (await SharedPreferences.getInstance()).setBool(pdfNightKey, _night);
  }

  Future<void> _onReady(PdfDocument doc, PdfViewerController c) async {
    final o = await doc.loadOutline();
    if (!mounted) return;
    setState(() {
      _outline = o;
      _count = doc.pages.length;
    });
  }

  void _openOutline() {
    final l = AppLocalizations.of(context);
    final rows = <(PdfOutlineNode, int)>[];
    void walk(List<PdfOutlineNode> ns, int depth) {
      for (final n in ns) {
        rows.add((n, depth));
        walk(n.children, depth + 1);
      }
    }

    walk(_outline, 0);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          builder: (_, sc) => Column(children: [
            ListTile(title: Text(l.pdfContents, style: Theme.of(ctx).textTheme.titleMedium)),
            const Divider(height: 1),
            Expanded(
              child: rows.isEmpty
                  ? Center(child: Text(l.pdfNoContents))
                  : ListView.builder(
                      controller: sc,
                      itemCount: rows.length,
                      itemBuilder: (_, i) {
                        final (n, depth) = rows[i];
                        return ListTile(
                          key: Key('outline-$i'),
                          dense: true,
                          contentPadding: EdgeInsets.only(left: 16.0 + depth * 16, right: 16),
                          title: Text(n.title),
                          trailing: n.dest == null ? null : Text('${n.dest!.pageNumber}'),
                          enabled: n.dest != null,
                          onTap: () {
                            Navigator.of(ctx).pop();
                            _ctrl.goToDest(n.dest);
                          },
                        );
                      },
                    ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FutureBuilder<(int, bool)>(
      future: _prefs,
      builder: (c, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final viewer = PdfViewer.data(
          widget.bytes,
          sourceName: widget.name,
          controller: _ctrl,
          initialPageNumber: snap.data!.$1,
          params: PdfViewerParams(
            backgroundColor: Colors.grey.shade300,
            // Пошкоджений чи не PDF-файл: без цього студент бачить технічний текст помилки.
            errorBannerBuilder: (context, error, stackTrace, documentRef) =>
                Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.materialUnavailable, key: const Key('pdf-error'), textAlign: TextAlign.center))),
            onViewerReady: _onReady,
            onPageChanged: _savePage,
            pagePaintCallbacks: [_search.pageTextMatchPaintCallback],
          ),
        );
        return Stack(children: [
          Positioned.fill(child: _night ? ColorFiltered(key: const Key('pdf-night'), colorFilter: _invert, child: viewer) : viewer),
          Positioned(
            right: 8,
            top: 8,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(24),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  key: const Key('pdf-search'),
                  tooltip: l.pdfSearch,
                  color: Colors.white,
                  icon: const Icon(Icons.search),
                  onPressed: () => setState(() => _searching = true),
                ),
                IconButton(
                  key: const Key('pdf-outline'),
                  tooltip: l.pdfContents,
                  color: Colors.white,
                  icon: const Icon(Icons.list),
                  onPressed: _openOutline,
                ),
                IconButton(
                  key: const Key('pdf-night-toggle'),
                  tooltip: l.pdfNightMode,
                  color: Colors.white,
                  icon: Icon(_night ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                  onPressed: _toggleNight,
                ),
              ]),
            ),
          ),
          if (_searching)
            Positioned(
              left: 8,
              right: 8,
              top: 8,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surface,
                child: Row(children: [
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('pdf-search-field'),
                      controller: _query,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(hintText: l.pdfSearch, border: InputBorder.none),
                      onChanged: _runSearch,
                      onSubmitted: (_) => _search.goToNextMatch(),
                    ),
                  ),
                  if (_query.text.trim().isNotEmpty)
                    Text(
                      _search.isSearching && _search.matches.isEmpty
                          ? '…'
                          : (_search.matches.isEmpty ? l.pdfNoMatches : '${(_search.currentIndex ?? 0) + 1} / ${_search.matches.length}'),
                      key: const Key('pdf-search-count'),
                    ),
                  IconButton(key: const Key('pdf-search-prev'), tooltip: l.pdfPrevMatch, icon: const Icon(Icons.keyboard_arrow_up), onPressed: _search.matches.isEmpty ? null : _search.goToPrevMatch),
                  IconButton(key: const Key('pdf-search-next'), tooltip: l.pdfNextMatch, icon: const Icon(Icons.keyboard_arrow_down), onPressed: _search.matches.isEmpty ? null : _search.goToNextMatch),
                  IconButton(key: const Key('pdf-search-close'), tooltip: l.closeSearch, icon: const Icon(Icons.close), onPressed: _closeSearch),
                ]),
              ),
            ),
          if (_page != null && _count > 0)
            Positioned(
              left: 12,
              bottom: 12,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                  child: Text('$_page / $_count', key: const Key('pdf-page'), style: const TextStyle(color: Colors.white)),
                ),
              ),
            ),
        ]);
      },
    );
  }
}
