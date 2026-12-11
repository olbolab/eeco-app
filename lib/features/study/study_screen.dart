import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/session.dart';
import '../../core/theme.dart';
import '../certificates/certificate_screen.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';

final studyProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getMap('/me/study'));

class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(title: Text(l.studyTitle)),
      body: ref.watch(studyProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: FilledButton(onPressed: () => ref.invalidate(studyProvider), child: Text(l.retry))),
            data: (d) {
              final items = (d['items'] as List).cast<Map>();
              final level = d['level'] as int;
              final from = d['hours_counting_from'] as String?;
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(studyProvider),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(level > 0 ? l.studyLevel(level) : l.studyLevelNone, key: const Key('study-level'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: EecoColors.gold)),
                        const SizedBox(height: 8),
                        Text(l.studyHours(d['hours_total'] as int), key: const Key('study-hours')),
                        if (from != null) Text(l.studyCountingFrom(DateFormat.yMMMd(loc).format(DateTime.parse(from))), style: Theme.of(context).textTheme.bodySmall),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._certs(context, ref, l),
                  if (items.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l.studyEmpty))),
                  for (final i in items) _Item(i, loc),
                ]),
              );
            },
          ),
    );
  }
}

List<Widget> _certs(BuildContext context, WidgetRef ref, AppLocalizations l) {
  final certs = ref.watch(myCertificatesProvider).asData?.value ?? const [];
  if (certs.isEmpty) return const [];
  return [
    Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.myCertificates, style: Theme.of(context).textTheme.titleMedium)),
    for (final c in certs)
      Card(
        child: ListTile(
          key: Key('cert:${c['id']}'),
          leading: const Icon(Icons.workspace_premium, color: EecoColors.gold),
          title: Text(c['title'] as String),
          subtitle: Text(l.studyCertificate(c['number'] as String)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/certificate/${c['id']}'),
        ),
      ),
    const SizedBox(height: 8),
  ];
}

class _Item extends StatelessWidget {
  const _Item(this.i, this.loc);
  final Map i;
  final String loc;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final status = switch (i['status']) {
      'visited' => l.studyStatusVisited,
      'wait' => l.studyStatusWait,
      'repeatedly' => l.studyStatusRepeatedly,
      'missed' => l.studyStatusMissed,
      _ => '${i['status']}',
    };
    final date = i['starts_at'] == null ? null : DateFormat.yMMMd(loc).format(DateTime.parse(i['starts_at'] as String).toLocal());
    final archive = i['archive'] == true;
    final parts = [status, ?date, if (i['city'] case final String city) city, ?(i['hours'] == null ? null : '${i['hours']} h'), if (archive) l.studyArchive];
    return Opacity(
      opacity: archive ? 0.6 : 1,
      child: Card(
        child: ListTile(
          key: Key('study:${i['seminar_id']}'),
          leading: Icon(i['status'] == 'visited' ? Icons.check_circle : (i['status'] == 'missed' ? Icons.cancel_outlined : Icons.event)),
          title: Text(i['title'] as String),
          subtitle: Text([parts.join(' · '), if (i['certificate'] != null) l.studyCertificate(i['certificate'] as String)].join('\n')),
          isThreeLine: i['certificate'] != null,
        ),
      ),
    );
  }
}
