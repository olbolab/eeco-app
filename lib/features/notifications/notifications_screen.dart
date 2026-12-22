import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';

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
        TextButton(
          onPressed: () async {
            await ref.read(apiProvider).post('/notifications/read-all');
            ref.invalidate(notificationsProvider);
          },
          child: Text(l.markAllRead),
        ),
      ]),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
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
                        await ref.read(apiProvider).post('/notifications/${n['id']}/read');
                        ref.invalidate(notificationsProvider);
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
