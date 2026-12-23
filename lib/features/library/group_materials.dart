import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/retry_view.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import 'library_screen.dart' show MaterialViewer;
import '../../core/skeleton.dart';

final groupMaterialsProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/library/materials?group=1'));

/// Матеріали, призначені навчальним групам користувача (M5-3).
class GroupMaterialsScreen extends ConsumerWidget {
  const GroupMaterialsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.studyGroupMaterials)),
      body: ref.watch(groupMaterialsProvider).when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(groupMaterialsProvider)),
            data: (items) => RefreshIndicator(
              onRefresh: () async => ref.invalidate(groupMaterialsProvider),
              child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
                if (items.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.empty, textAlign: TextAlign.center)),
                for (final m in items)
                  ListTile(
                    key: Key('group-material-${m['id']}'),
                    leading: Icon(m['locked'] == true ? Icons.lock_outline : Icons.description_outlined),
                    title: Text(m['title'] as String),
                    onTap: m['locked'] == true ? null : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MaterialViewer(material: m))),
                  ),
              ]),
            ),
          ),
    );
  }
}
