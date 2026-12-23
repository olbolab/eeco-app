import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/retry_view.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import 'library_screen.dart';
import '../../core/skeleton.dart';

/// Структура бібліотеки «напрям → рівень → тема» з кількістю доступних матеріалів.
final libraryTreeProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) => ref.watch(apiProvider).getList('/library/tree'));

class LibraryTreeScreen extends ConsumerWidget {
  const LibraryTreeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(libraryTreeProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.libraryStructure)),
      body: async.when(
        loading: () => const SkeletonList(),
        error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(libraryTreeProvider)),
        data: (dirs) => dirs.isEmpty
            ? Center(child: Text(l.empty, key: const Key('tree-empty')))
            : ListView(children: [for (final d in dirs) _direction(context, l, d)]),
      ),
    );
  }

  void _open(BuildContext context, {String? category, int? level, String? topic, required String title}) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LibraryScreen(category: category, level: level, topic: topic, title: title)));
  }

  Widget _direction(BuildContext context, AppLocalizations l, Map<String, dynamic> d) {
    final code = d['code'] as String;
    final name = (d['name'] as String?) ?? l.libraryNoDirection;
    final category = code.isEmpty ? null : code;
    return ExpansionTile(
      key: Key('tree-dir:$code'),
      title: Text('$name (${d['count']})'),
      children: [
        for (final lv in (d['levels'] as List).cast<Map<String, dynamic>>())
          _level(context, l, category, name, lv),
      ],
    );
  }

  Widget _level(BuildContext context, AppLocalizations l, String? category, String dirName, Map<String, dynamic> lv) {
    final n = lv['level'] as int;
    final label = n == 0 ? l.libraryNoLevel : '${l.libraryLevelWord} $n';
    final level = n == 0 ? null : n;
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: ExpansionTile(
        key: Key('tree-level:${category ?? ''}:$n'),
        title: Text('$label (${lv['count']})'),
        children: [
          for (final t in (lv['topics'] as List).cast<Map<String, dynamic>>())
            ListTile(
              key: Key('tree-topic:${category ?? ''}:$n:${t['topic'] ?? ''}'),
              contentPadding: const EdgeInsets.only(left: 32, right: 16),
              title: Text('${t['topic'] ?? l.libraryNoTopic} (${t['count']})'),
              trailing: const Icon(Icons.chevron_right),
              // Матеріали без теми окремо не відкриваються: фільтра «без теми» сервер не має.
              onTap: t['topic'] == null ? null : () => _open(context, category: category, level: level, topic: t['topic'] as String, title: '$dirName · $label · ${t['topic']}'),
            ),
        ],
      ),
    );
  }
}
