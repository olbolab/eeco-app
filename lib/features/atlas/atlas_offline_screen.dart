import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/atlas_offline.dart';
import '../../l10n/app_localizations.dart';

/// «Атлас офлайн»: завантажити, оновити або видалити копію атласу на пристрої (ТЗ M7-6).
class AtlasOfflineScreen extends ConsumerWidget {
  const AtlasOfflineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final info = ref.watch(atlasOfflineInfoProvider).asData?.value;
    final dl = ref.watch(atlasDownloaderProvider);
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(title: Text(l.atlasOffline)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.atlasOfflineIntro),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (info == null)
                Text(l.atlasOfflineNone, key: const Key('offline-status'))
              else ...[
                Text(l.atlasOfflineReady(info.points, info.images), key: const Key('offline-status')),
                if (info.images < info.imagesTotal) Text(l.atlasOfflineImagesLeft(info.imagesTotal - info.images), key: const Key('offline-partial')),
                if (info.generatedAt != null) Text(l.atlasOfflineUpdated(DateFormat.yMMMd(locale).add_Hm().format(info.generatedAt!)), style: Theme.of(context).textTheme.bodySmall),
              ],
              if (dl.running) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(key: const Key('offline-progress'), value: dl.total == 0 ? null : dl.done / dl.total),
                const SizedBox(height: 4),
                Text(l.atlasOfflineProgress(dl.done, dl.total)),
              ],
              if (dl.failed) Padding(padding: const EdgeInsets.only(top: 12), child: Text(l.atlasOfflineFailed, key: const Key('offline-failed'), style: TextStyle(color: Theme.of(context).colorScheme.error))),
              if (dl.upToDate) Padding(padding: const EdgeInsets.only(top: 12), child: Text(l.atlasOfflineUpToDate, key: const Key('offline-uptodate'))),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('offline-download'),
          onPressed: dl.running ? null : () => ref.read(atlasDownloaderProvider.notifier).run(),
          icon: const Icon(Icons.download),
          label: Text(info == null ? l.atlasOfflineDownload : l.atlasOfflineUpdate),
        ),
        if (info != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('offline-delete'),
            onPressed: dl.running ? null : () => ref.read(atlasDownloaderProvider.notifier).remove(),
            icon: const Icon(Icons.delete_outline),
            label: Text(l.atlasOfflineDelete),
          ),
        ],
      ]),
    );
  }
}
