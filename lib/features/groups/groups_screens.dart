import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';
import '../teacher/teacher_screens.dart' show announceDialog;

final myGroupsProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getMap('/me/groups'));
final teacherGroupsProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getMap('/teacher/groups'));
final _teacherGroupProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, int>((ref, id) => ref.watch(apiProvider).getMap('/teacher/groups/$id'));

String _groupSubtitle(Map g) => [if (g['region'] != null) g['region'], if (g['level'] != null) '${g['level']}'].join(' · ');

/// «Мои группы» студента: группа, кураторы, обязательные семинары.
class MyGroupsScreen extends ConsumerWidget {
  const MyGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(title: Text(l.groupsTitle)),
      body: ref.watch(myGroupsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(myGroupsProvider)),
            data: (d) {
              final groups = (d['data'] as List).cast<Map>();
              if (groups.isEmpty) return Center(child: Text(l.groupsEmpty, key: const Key('groups-empty')));
              return RefreshIndicator(onRefresh: () async => ref.invalidate(myGroupsProvider), child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
                for (final g in groups) ...[
                  ListTile(
                    key: Key('group:${g['id']}'),
                    title: Text(g['title'] as String, style: Theme.of(context).textTheme.titleMedium),
                    subtitle: _groupSubtitle(g).isEmpty ? null : Text(_groupSubtitle(g)),
                  ),
                  if ((g['curators'] as List).isNotEmpty)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.how_to_reg),
                      title: Text(l.groupCurators),
                      subtitle: Text((g['curators'] as List).map((c) => (c as Map)['name']).join(', ')),
                    ),
                  if ((g['seminars'] as List).isNotEmpty) ...[
                    Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Text(l.groupSeminars, style: Theme.of(context).textTheme.labelLarge)),
                    for (final s in (g['seminars'] as List).cast<Map>())
                      ListTile(
                        key: Key('group-seminar:${s['id']}'),
                        dense: true,
                        title: Text(s['title'] as String),
                        subtitle: s['starts_at'] == null ? null : Text(DateFormat.yMMMd(loc).format(DateTime.parse(s['starts_at'] as String).toLocal())),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/seminars/${s['id']}'),
                      ),
                  ],
                  const Divider(),
                ],
              ]));
            },
          ),
    );
  }
}

/// Группы, которые ведёт преподаватель (куратор).
class TeacherGroupsScreen extends ConsumerWidget {
  const TeacherGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.groupsTitle)),
      body: ref.watch(teacherGroupsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(teacherGroupsProvider)),
            data: (d) {
              final groups = (d['data'] as List).cast<Map>();
              if (groups.isEmpty) return Center(child: Text(l.groupsEmpty, key: const Key('groups-empty')));
              return ListView(children: [
                for (final g in groups)
                  ListTile(
                    key: Key('tgroup:${g['id']}'),
                    title: Text(g['title'] as String),
                    subtitle: Text([_groupSubtitle(g), '${l.groupStudents}: ${g['members']}'].where((e) => e.isNotEmpty).join(' · ')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/teacher/group/${g['id']}'),
                  ),
              ]);
            },
          ),
    );
  }
}

/// Состав группы и объявление её студентам.
class TeacherGroupScreen extends ConsumerWidget {
  const TeacherGroupScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.groupsTitle), actions: [
        IconButton(
          key: const Key('group-announce'),
          tooltip: l.teacherAnnounce,
          icon: const Icon(Icons.campaign_outlined),
          onPressed: () => announceDialog(context, ref, '/teacher/groups/$id/announcements'),
        ),
      ]),
      body: ref.watch(_teacherGroupProvider(id)).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(_teacherGroupProvider(id))),
            data: (g) {
              final members = (g['members'] as List).cast<Map>();
              return ListView(children: [
                ListTile(title: Text(g['title'] as String, style: Theme.of(context).textTheme.titleMedium), subtitle: Text(_groupSubtitle(g))),
                Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 4), child: Text(l.groupStudents, style: Theme.of(context).textTheme.labelLarge)),
                if (members.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(l.groupStudentsEmpty, key: const Key('group-empty'))),
                for (final m in members) ListTile(key: Key('gstudent:${m['id']}'), leading: const Icon(Icons.person_outline), title: Text(m['name'] as String)),
              ]);
            },
          ),
    );
  }
}
