import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

final teacherSeminarsProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/teacher/seminars'));
final _rosterProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, int>((ref, id) => ref.watch(apiProvider).getMap('/teacher/seminars/$id/roster'));

/// Кабинет преподавателя: список собственных семинаров.
class TeacherSeminarsScreen extends ConsumerWidget {
  const TeacherSeminarsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(title: Text(l.teacherTitle)),
      body: ref.watch(teacherSeminarsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: FilledButton(onPressed: () => ref.invalidate(teacherSeminarsProvider), child: Text(l.retry))),
            data: (items) => items.isEmpty
                ? Center(child: Text(l.teacherEmpty, key: const Key('teacher-empty')))
                : ListView(children: [
                    for (final s in items)
                      ListTile(
                        key: Key('tseminar:${s['id']}'),
                        title: Text(s['title'] as String),
                        subtitle: Text([
                          if (s['starts_at'] != null) DateFormat.yMMMd(loc).format(DateTime.parse(s['starts_at'] as String).toLocal()),
                          if (s['city'] != null) s['city'] as String,
                          '${l.teacherRegistered}: ${s['registered']}, ${l.teacherVisited}: ${s['visited']}',
                        ].join(' · ')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/teacher/seminar/${s['id']}').then((_) => ref.invalidate(teacherSeminarsProvider)),
                      ),
                  ]),
          ),
    );
  }
}

/// Список участников семинара с отметкой «посетил / пропустил». Правила (окно по датам, чужие семинары) проверяет сервер.
class TeacherRosterScreen extends ConsumerStatefulWidget {
  const TeacherRosterScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<TeacherRosterScreen> createState() => _TeacherRosterState();
}

class _TeacherRosterState extends ConsumerState<TeacherRosterScreen> {
  Future<void> _mark(int userId, String status) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(apiProvider).putMap('/teacher/seminars/${widget.id}/attendance', {'user_id': userId, 'status': status});
      ref.invalidate(_rosterProvider(widget.id));
    } on ApiException {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.attendanceFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.teacherTitle)),
      body: ref.watch(_rosterProvider(widget.id)).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: FilledButton(onPressed: () => ref.invalidate(_rosterProvider(widget.id)), child: Text(l.retry))),
            data: (d) {
              final canMark = (d['seminar'] as Map)['can_mark'] == true;
              final rows = (d['data'] as List).cast<Map>();
              return ListView(children: [
                ListTile(title: Text((d['seminar'] as Map)['title'] as String, style: Theme.of(context).textTheme.titleMedium)),
                if (!canMark) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(l.teacherMarkLocked, key: const Key('mark-locked'))),
                for (final r in rows)
                  ListTile(
                    key: Key('student:${r['user_id']}'),
                    title: Text(r['name'] as String),
                    subtitle: Text([
                      '…${r['phone_tail']}',
                      switch (r['certificate']) { 'issued' => l.certIssued, 'missing_number' => l.certMissingNumber, _ => null } ?? '',
                    ].where((e) => e.isNotEmpty).join(' · ')),
                    trailing: SegmentedButton<String>(
                      showSelectedIcon: false,
                      emptySelectionAllowed: true,
                      segments: [
                        ButtonSegment(value: 'visited', icon: const Icon(Icons.check, key: Key('v')), tooltip: l.attendanceVisited),
                        ButtonSegment(value: 'missed', icon: const Icon(Icons.close), tooltip: l.attendanceMissed),
                      ],
                      selected: {if (r['status'] == 'visited' || r['status'] == 'missed') r['status'] as String},
                      onSelectionChanged: !canMark || r['status'] == 'repeatedly'
                          ? null
                          : (v) => _mark(r['user_id'] as int, v.isEmpty ? 'wait' : v.first),
                    ),
                  ),
              ]);
            },
          ),
    );
  }
}
