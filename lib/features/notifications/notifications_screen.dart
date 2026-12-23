import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/push.dart' show openDeeplink;
import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../core/queued_notice.dart';
import '../../l10n/app_localizations.dart';
import '../../core/skeleton.dart';
import '../seminars/seminars.dart' show urlOpenerProvider;

final notificationsProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/notifications'));

final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async => (await ref.watch(apiProvider).getMap('/notifications/unread-count'))['count'] as int);

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});
  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  /// Старші сповіщення, догорнуті кнопкою «Показати ще» (перша сторінка — 100 останніх).
  final List<Map<String, dynamic>> _older = [];
  bool _noMore = false;
  bool _loading = false;

  /// Позначає прочитаним одне сповіщення або всі ([id] = null); без мережі — відкладено.
  Future<void> _read(Object? id) async {
    final api = ref.read(apiProvider);
    final sent = await api.sendOrQueue('POST', id == null ? '/notifications/read-all' : '/notifications/$id/read');
    if (!sent) {
      await api.patchCache('/notifications', (json) {
        for (final n in json['data'] as List) {
          if (id == null || n['id'] == id) n['read'] = true;
        }
      });
    }
    if (!sent && mounted) showQueued(context);
    ref.invalidate(notificationsProvider);
  }

  Future<void> _loadMore(List<Map<String, dynamic>> first) async {
    final last = (_older.isNotEmpty ? _older.last : first.last)['id'];
    setState(() => _loading = true);
    try {
      final rows = await ref.read(apiProvider).getList('/notifications?before=$last');
      if (!mounted) return;
      setState(() {
        _older.addAll(rows);
        if (rows.length < 100) _noMore = true;
      });
    } on ApiException {
      // кнопка лишається: можна повторити
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.listen(notificationsProvider, (_, _) {
      _older.clear();
      _noMore = false;
    });
    final async = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.notifications), actions: [
        if (MediaQuery.textScalerOf(context).scale(1) > 1.3)
          IconButton(tooltip: l.markAllRead, icon: const Icon(Icons.done_all), onPressed: () => _read(null))
        else
          TextButton(onPressed: () => _read(null), child: Text(l.markAllRead)),
      ]),
      body: async.when(
        loading: () => const SkeletonList(),
        error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(notificationsProvider)),
        data: (first) {
          final items = [...first, ..._older];
          return items.isEmpty
              ? Center(child: Text(l.empty))
              : RefreshIndicator(
                  onRefresh: () async => ref.invalidate(notificationsProvider),
                  child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
                  for (final n in items)
                    ListTile(
                      leading: Icon(n['read'] == true ? Icons.notifications_none : Icons.notifications_active),
                      title: Text(n['title'] as String, style: TextStyle(fontWeight: n['read'] == true ? FontWeight.normal : FontWeight.bold)),
                      subtitle: Text(n['body'] as String),
                      onTap: () async {
                        final router = GoRouter.of(context);
                        final openUrl = ref.read(urlOpenerProvider);
                        await _read(n['id']);
                        await openDeeplink(router, openUrl, n['deeplink'] as String?, push: true);
                      },
                    ),
                  if (first.length >= 100 && !_noMore)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: OutlinedButton(
                        key: const Key('notifications-more'),
                        onPressed: _loading ? null : () => _loadMore(first),
                        child: _loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l.loadMore),
                      ),
                    ),
                ]));
        },
      ),
    );
  }
}
