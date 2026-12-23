import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/mini_markdown.dart';
import '../../core/retry_view.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import '../../core/skeleton.dart';

/// Вільні сторінки з адмінки («Сторінки»), які позначені «показувати в меню»: назви для списку в розділі «Про застосунок».
final menuPagesProvider = FutureProvider.autoDispose<List<({String slug, String title})>>((ref) async {
  final r = await ref.watch(apiProvider).getMap('/pages');
  return [
    for (final e in (r['items'] as List? ?? const []))
      if (e is Map && e['slug'] is String) (slug: e['slug'] as String, title: (e['title'] as String?) ?? e['slug'] as String),
  ];
});

final pageProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, slug) => ref.watch(apiProvider).getMap('/pages/$slug'));

/// Одна вільна сторінка: заголовок і текст (markdown) мовою користувача.
class StaticPageScreen extends ConsumerWidget {
  const StaticPageScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(pageProvider(slug));
    return Scaffold(
      appBar: AppBar(title: Text(async.asData?.value['title'] as String? ?? '')),
      body: async.when(
        loading: () => const SkeletonList(),
        error: (e, _) => e is ApiException && e.status == 404
            ? Center(child: Text(l.pageGone, key: const Key('page-gone')))
            : RetryView(error: e, onRetry: () => ref.invalidate(pageProvider(slug))),
        data: (p) => ListView(padding: const EdgeInsets.all(16), children: [MiniMarkdown((p['markdown'] as String?) ?? '')]),
      ),
    );
  }
}
