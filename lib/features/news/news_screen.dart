import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';
import '../../core/mini_markdown.dart';
import '../seminars/seminars.dart' show urlOpenerProvider;

class NewsItem {
  const NewsItem({required this.id, required this.title, this.summary, this.imageUrl, this.pinned = false, this.publishedAt, this.cursor, this.body, this.videoUrl});
  final int id;
  final String title;
  final String? summary, imageUrl, cursor, body, videoUrl;
  final bool pinned;
  final DateTime? publishedAt;

  factory NewsItem.fromJson(Map<String, dynamic> j) => NewsItem(
        id: j['id'] as int,
        title: (j['title'] as String?) ?? '',
        summary: j['summary'] as String?,
        imageUrl: j['image_url'] as String?,
        pinned: j['pinned'] as bool? ?? false,
        publishedAt: j['published_at'] == null ? null : DateTime.parse(j['published_at'] as String).toLocal(),
        cursor: j['cursor'] as String?,
        body: j['body'] as String?,
        videoUrl: j['video_url'] as String?,
      );
}

String _path(String base, String lang, [String? cursor]) =>
    Uri(path: base, queryParameters: {'lang': lang, 'cursor': ?cursor}).toString();

/// Перша сторінка новин (до [limit] штук) — для каруселі на головній.
final newsPreviewProvider = FutureProvider.autoDispose.family<List<NewsItem>, int>((ref, limit) async {
  final lang = ref.watch(localeProvider).languageCode;
  final rows = await ref.watch(apiProvider).getList(_path('/news', lang));
  return rows.map(NewsItem.fromJson).take(limit).toList();
});

final newsItemProvider = FutureProvider.autoDispose.family<NewsItem, int>((ref, id) async {
  final lang = ref.watch(localeProvider).languageCode;
  return NewsItem.fromJson(await ref.watch(apiProvider).getMap(_path('/news/$id', lang)));
});

class NewsListState {
  const NewsListState({this.items = const [], this.next, this.loadingMore = false, this.moreFailed = false});
  final List<NewsItem> items;
  final String? next;
  final bool loadingMore, moreFailed;
}

/// Стрічка з курсорною пагінацією: перша сторінка при відкритті, далі «Показати ще».
class NewsListNotifier extends AsyncNotifier<NewsListState> {
  @override
  Future<NewsListState> build() async {
    final lang = ref.watch(localeProvider).languageCode;
    final res = await ref.read(apiProvider).getMap(_path('/news', lang));
    return NewsListState(items: _items(res), next: res['next_cursor'] as String?);
  }

  List<NewsItem> _items(Map<String, dynamic> res) => [for (final e in (res['data'] as List)) NewsItem.fromJson(Map<String, dynamic>.from(e as Map))];

  Future<void> more() async {
    final s = state.asData?.value;
    if (s == null || s.next == null || s.loadingMore) return;
    state = AsyncData(NewsListState(items: s.items, next: s.next, loadingMore: true));
    try {
      final lang = ref.read(localeProvider).languageCode;
      final res = await ref.read(apiProvider).getMap(_path('/news', lang, s.next));
      state = AsyncData(NewsListState(items: [...s.items, ..._items(res)], next: res['next_cursor'] as String?));
    } on ApiException {
      state = AsyncData(NewsListState(items: s.items, next: s.next, moreFailed: true));
    }
  }
}

final newsListProvider = AsyncNotifierProvider.autoDispose<NewsListNotifier, NewsListState>(NewsListNotifier.new);

String _date(BuildContext context, DateTime? d) => d == null ? '' : DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(d);

class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(newsListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.tileNews)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(newsListProvider)),
        data: (s) => s.items.isEmpty
            ? Center(child: Text(l.newsEmpty))
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(newsListProvider),
                child: ListView(children: [
                  for (final n in s.items) NewsCard(n),
                  if (s.next != null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: s.loadingMore
                            ? const CircularProgressIndicator()
                            : OutlinedButton(key: const Key('news-more'), onPressed: () => ref.read(newsListProvider.notifier).more(), child: Text(s.moreFailed ? l.retry : l.newsMore)),
                      ),
                    ),
                ]),
              ),
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  const NewsCard(this.n, {super.key});
  final NewsItem n;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('news:${n.id}'),
        onTap: () => context.push('/news/${n.id}'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (n.imageUrl != null)
            Image.network(n.imageUrl!, height: 160, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (n.pinned) Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [const Icon(Icons.push_pin, size: 14), const SizedBox(width: 4), Text(l.newsPinned, style: Theme.of(context).textTheme.labelSmall)])),
              Text(n.title, style: Theme.of(context).textTheme.titleMedium),
              if (n.summary != null && n.summary!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(n.summary!)),
              Padding(padding: const EdgeInsets.only(top: 8), child: Text(_date(context, n.publishedAt), style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class NewsDetailScreen extends ConsumerWidget {
  const NewsDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(newsItemProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(l.tileNews)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: e is ApiException && e.status == 404
              ? Text(l.newsGone, key: const Key('news-gone'))
              : FilledButton(onPressed: () => ref.invalidate(newsItemProvider(id)), child: Text(l.retry)),
        ),
        data: (n) => ListView(children: [
          if (n.imageUrl != null) Image.network(n.imageUrl!, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(n.title, key: const Key('news-title'), style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(_date(context, n.publishedAt), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              SelectionArea(child: KeyedSubtree(key: const Key('news-body'), child: MiniMarkdown(n.body ?? n.summary ?? ''))),
              if (n.videoUrl != null && n.videoUrl!.startsWith('https://'))
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: FilledButton.icon(
                    key: const Key('news-video'),
                    onPressed: () => ref.read(urlOpenerProvider)(Uri.parse(n.videoUrl!)),
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(l.newsWatchVideo),
                  ),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
