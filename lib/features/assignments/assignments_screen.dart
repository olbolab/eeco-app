import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../core/queued_notice.dart';
import '../../l10n/app_localizations.dart';
import '../seminars/seminars.dart' show urlOpenerProvider;
import '../../core/skeleton.dart';

final assignmentsProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/me/assignments'));

String fmtDue(BuildContext context, String iso) => DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(DateTime.parse(iso));

/// Кнопка вкладення: файл відкривається назовні за коротким підписаним посиланням.
Widget assignmentFile(BuildContext context, WidgetRef ref, Map file, Object? id) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: Key('assignment-file:$id'),
        onPressed: () => ref.read(urlOpenerProvider)(Uri.parse(file['url'] as String)),
        icon: const Icon(Icons.attach_file, size: 18),
        label: Text(AppLocalizations.of(context).assignmentOpenFile('${file['name']}')),
      ),
    );

/// Задания студента по его семинарам; галочка «выполнено» ставится самим студентом.
class AssignmentsScreen extends ConsumerWidget {
  const AssignmentsScreen({super.key});

  Future<void> _toggle(BuildContext context, WidgetRef ref, Map a, bool done) async {
    final l = AppLocalizations.of(context);
    try {
      final path = '/me/assignments/${a['id']}/done';
      final api = ref.read(apiProvider);
      final sent = await api.sendOrQueue(done ? 'PUT' : 'DELETE', path, body: done ? <String, dynamic>{} : null);
      if (!sent) {
        await api.patchCache('/me/assignments', (json) {
          for (final x in json['data'] as List) {
            if (x['id'] == a['id']) x['done'] = done;
          }
        });
      }
      if (!sent && context.mounted) showQueued(context);
      ref.invalidate(assignmentsProvider);
    } on ApiException {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.assignmentsFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.assignmentsTitle)),
      body: ref.watch(assignmentsProvider).when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(assignmentsProvider)),
            data: (items) => items.isEmpty
                ? Center(child: Text(l.assignmentsEmpty, key: const Key('assignments-empty')))
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(assignmentsProvider),
                    child: ListView(children: [
                      for (final a in items.cast<Map>())
                        CheckboxListTile(
                          key: Key('assignment:${a['id']}'),
                          value: a['done'] == true,
                          onChanged: (v) => _toggle(context, ref, a, v ?? false),
                          title: Text(a['title'] as String),
                          isThreeLine: a['body'] != null || a['feedback'] != null || a['file'] != null,
                          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text([
                              a['seminar'] as String,
                              if (a['due_on'] != null) '${l.assignmentsDueLabel}: ${fmtDue(context, a['due_on'] as String)}',
                              if (a['body'] != null) a['body'] as String,
                            ].join('\n')),
                            if (a['file'] is Map) assignmentFile(context, ref, a['file'] as Map, a['id']),
                            // коментар викладача (M11-6)
                            if (a['feedback'] is Map)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  '${l.feedbackFromTeacher}: ${(a['feedback'] as Map)['body']}',
                                  key: Key('assignment-feedback:${a['id']}'),
                                  style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.w600),
                                ),
                              ),
                          ]),
                        ),
                    ]),
                  ),
          ),
    );
  }
}
