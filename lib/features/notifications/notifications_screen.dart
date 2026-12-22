import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';

final notificationsProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/notifications'));

final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async => (await ref.watch(apiProvider).getMap('/notifications/unread-count'))['count'] as int);

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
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
        data: (items) => items.isEmpty
            ? Center(child: Text(l.empty))
            : ListView(children: [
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
              ]),
      ),
    );
  }
}
