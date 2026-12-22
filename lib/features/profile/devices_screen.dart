import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';

class DeviceSession {
  const DeviceSession({required this.id, this.platform, this.lastUsedAt, required this.current});
  final int id;
  final String? platform;
  final DateTime? lastUsedAt;
  final bool current;

  factory DeviceSession.fromJson(Map<String, dynamic> j) => DeviceSession(
        id: j['id'] as int,
        platform: j['platform'] as String?,
        lastUsedAt: (j['last_used_at'] ?? j['signed_in_at']) == null ? null : DateTime.parse((j['last_used_at'] ?? j['signed_in_at']) as String).toLocal(),
        current: j['current'] as bool? ?? false,
      );
}

final devicesProvider = FutureProvider.autoDispose<List<DeviceSession>>((ref) async {
  return (await ref.watch(apiProvider).getList('/me/devices')).map(DeviceSession.fromJson).toList();
});

/// «Мої пристрої»: активні входи; чужі сеанси можна завершити, поточний — лише через «Вийти».
class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  Future<void> _end(BuildContext context, WidgetRef ref, DeviceSession d) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.deviceEndConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(key: const Key('confirm-end-device'), onPressed: () => Navigator.pop(c, true), child: Text(l.deviceEnd)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(apiProvider).delete('/me/devices/${d.id}');
    } on ApiException catch (e) {
      if (e.status != 404) messenger.showSnackBar(SnackBar(content: Text(l.retry)));
    }
    ref.invalidate(devicesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final async = ref.watch(devicesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.devicesTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(devicesProvider)),
        data: (items) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(devicesProvider),
          child: ListView(children: [
            Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: Text(l.devicesNote, style: Theme.of(context).textTheme.bodySmall)),
            for (final d in items)
              ListTile(
                key: Key('device:${d.id}'),
                leading: Icon(d.platform == 'ios' ? Icons.phone_iphone : Icons.phone_android),
                title: Text(d.current ? l.deviceThisDevice : (d.platform ?? l.deviceUnknown)),
                subtitle: d.lastUsedAt == null ? null : Text(l.deviceLastActive(DateFormat.yMMMd(locale).add_Hm().format(d.lastUsedAt!))),
                trailing: d.current ? null : TextButton(key: Key('end-device:${d.id}'), onPressed: () => _end(context, ref, d), child: Text(l.deviceEnd)),
              ),
          ]),
        ),
      ),
    );
  }
}
