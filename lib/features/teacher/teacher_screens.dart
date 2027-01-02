import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/avatar.dart';
import '../../core/bootstrap.dart';
import '../../core/file_pick.dart';
import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../core/qr.dart';
import '../../core/queued_notice.dart';
import '../../l10n/app_localizations.dart';
import '../assignments/assignments_screen.dart' show fmtDue;
import '../study/study_screen.dart' show fmtHours;
import '../../core/skeleton.dart';

final teacherHoursProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getMap('/teacher/hours'));

class TeacherHoursScreen extends ConsumerWidget {
  const TeacherHoursScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.teacherHoursTitle)),
      body: ref.watch(teacherHoursProvider).when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(teacherHoursProvider)),
            data: (d) {
              final items = (d['items'] as List).cast<Map>();
              if (items.isEmpty) return Center(child: Text(l.teacherHoursEmpty, key: const Key('hours-empty')));
              return ListView(children: [
                Padding(padding: const EdgeInsets.all(16), child: Text(l.teacherHoursTotal(fmtHours(d['total'] as num)), key: const Key('hours-total'), style: Theme.of(context).textTheme.titleMedium)),
                for (final i in items)
                  ListTile(
                    title: Text((i['title'] as String?) ?? '—'),
                    subtitle: Text([
                      if (i['date'] != null) DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(DateTime.parse(i['date'] as String)),
                      if (i['city'] != null) i['city'],
                    ].join(' · ')),
                    trailing: Text(fmtHours(i['hours'] as num)),
                  ),
              ]);
            },
          ),
    );
  }
}

final teacherSeminarsProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(apiProvider).getList('/teacher/seminars'),
);
final _rosterProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, int>(
      (ref, id) =>
          ref.watch(apiProvider).getMap('/teacher/seminars/$id/roster'),
    );

/// Асистент без ролі викладача: бачить учасників призначених семінарів і відмічає присутність; контактів, оцінок, оголошень і матеріалів немає.
bool isAssistantOnly(WidgetRef ref) {
  final roles = ((ref.watch(sessionProvider).user?['roles'] as List?) ?? const []).cast<Object?>();
  return roles.contains('assistant') && !roles.contains('teacher');
}

/// Кабинет преподавателя: список собственных семинаров.
class TeacherSeminarsScreen extends ConsumerWidget {
  const TeacherSeminarsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toString();
    final assistant = isAssistantOnly(ref);
    final groupsOn = ref.watch(bootstrapProvider).asData?.value.stateOf('groups') != 'off';
    return Scaffold(
      appBar: AppBar(title: Text(l.teacherTitle), actions: assistant ? const [] : [
        if (groupsOn) IconButton(key: const Key('t-groups'), tooltip: l.groupsTitle, icon: const Icon(Icons.groups_outlined), onPressed: () => context.push('/teacher/groups')),
        IconButton(key: const Key('t-materials'), tooltip: l.teacherMaterials, icon: const Icon(Icons.upload_file), onPressed: () => context.push('/teacher/materials')),
        IconButton(key: const Key('t-presentations'), tooltip: l.teacherPresentations, icon: const Icon(Icons.slideshow), onPressed: () => context.push('/teacher/presentations', extra: l.teacherPresentations)),
        IconButton(key: const Key('t-hours'), tooltip: l.teacherHoursTitle, icon: const Icon(Icons.schedule), onPressed: () => context.push('/teacher/hours')),
      ]),
      body: ref
          .watch(teacherSeminarsProvider)
          .when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(teacherSeminarsProvider)),
            data: (items) => items.isEmpty
                ? Center(
                    child: Text(
                      l.teacherEmpty,
                      key: const Key('teacher-empty'),
                    ),
                  )
                : ListView(
                    children: [
                      for (final s in items)
                        ListTile(
                          key: Key('tseminar:${s['id']}'),
                          title: Text(s['title'] as String),
                          subtitle: Text(
                            [
                              if (s['starts_at'] != null)
                                DateFormat.yMMMd(loc).format(
                                  DateTime.parse(s['starts_at'] as String)
                                      .toLocal(),
                                ),
                              if (s['city'] != null) s['city'] as String,
                              // Викладач учасників не бачить (директор, 26.12.2026): лічильників для нього сервер не віддає.
                              if (s['registered'] != null) '${l.teacherRegistered}: ${s['registered']}, ${l.teacherVisited}: ${s['visited']}',
                            ].join(' · '),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context
                              .push('/teacher/seminar/${s['id']}')
                              .then(
                                (_) => ref.invalidate(teacherSeminarsProvider),
                              ),
                        ),
                    ],
                  ),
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
  /// Відмітка відвідування: без мережі стає в чергу, а збережений список одразу показує її.
  Future<void> _attendance(String path, Map<String, Object?> body, String key, void Function(Map<String, dynamic> row) edit) async {
    final l = AppLocalizations.of(context);
    try {
      final api = ref.read(apiProvider);
      final sent = await api.sendOrQueue('PUT', '/teacher/seminars/${widget.id}/$path', body: body, key: key);
      if (!sent) {
        await api.patchCache('/teacher/seminars/${widget.id}/roster', (json) {
          for (final row in (json['data'] as List).cast<Map<String, dynamic>>()) {
            if (row['user_id'] == body['user_id']) edit(row);
          }
        });
      }
      if (!sent && mounted) showQueued(context);
      ref.invalidate(_rosterProvider(widget.id));
    } on ApiException {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.attendanceFailed)));
    }
  }

  Future<void> _mark(int userId, String status) =>
      _attendance('attendance', {'user_id': userId, 'status': status}, 'attendance:${widget.id}:$userId', (row) => row['status'] = status);

  /// Отметка одного дня многодневного семинара: нет отметки → был → не был → нет отметки.
  Future<void> _markDay(int userId, String day, bool? current) {
    final next = current == null ? true : (current ? false : null);
    return _attendance('attendance-day', {'user_id': userId, 'day': day, 'present': next}, 'attendance:${widget.id}:$userId:$day', (row) {
      row['days'] = [
        for (final m in (row['days'] as List? ?? const [])) if (m['date'] != day) m,
        if (next != null) {'date': day, 'present': next},
      ];
    });
  }

  /// Результат экзамена: «сдан / не сдан»; снятие выбора возвращает «ожидает».
  Future<void> _examResult(int userId, int examId, String status) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(apiProvider).putMap(
        '/teacher/seminars/${widget.id}/exams/$examId/result',
        {'user_id': userId, 'status': status},
      );
      ref.invalidate(_rosterProvider(widget.id));
    } on ApiException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.attendanceFailed)));
      }
    }
  }

  /// Объявление всем участникам семинара.
  Future<void> _announce() => announceDialog(context, ref, '/teacher/seminars/${widget.id}/announcements');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final assistant = isAssistantOnly(ref);
    // Завдання й оголошення викладача вимкнено за рішенням директора (26.12.2026); код лишається, сервер вмикає прапорцем.
    final participantTools = !assistant && (ref.watch(bootstrapProvider).asData?.value.teacherParticipantTools ?? false);
    return Scaffold(
      appBar: AppBar(title: Text(l.teacherTitle), actions: [
        if (ref.watch(sessionProvider).user?['roles'] case final List r when r.contains('assistant')) IconButton(key: const Key('t-code'), tooltip: l.attendanceCodeTitle, icon: const Icon(Icons.pin_outlined), onPressed: () => context.push('/teacher/seminar/${widget.id}/code')),
        if (participantTools) IconButton(key: const Key('t-assignments'), tooltip: l.assignmentsTitle, icon: const Icon(Icons.assignment_outlined), onPressed: () => context.push('/teacher/seminar/${widget.id}/assignments')),
        if (participantTools) IconButton(key: const Key('t-announce'), tooltip: l.teacherAnnounce, icon: const Icon(Icons.campaign_outlined), onPressed: _announce),
      ]),
      body: ref
          .watch(_rosterProvider(widget.id))
          .when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(_rosterProvider(widget.id))),
            data: (d) {
              final canMark = (d['seminar'] as Map)['can_mark'] == true;
              final rows = (d['data'] as List).cast<Map>();
              final days = ((d['seminar'] as Map)['days'] as List? ?? const [])
                  .cast<String>();
              final today = (d['seminar'] as Map)['today'] as String? ?? '';
              final exams = isAssistantOnly(ref) ? const <Map>[] : (d['exams'] as List? ?? const []).cast<Map>();
              Widget details(Map r) => Text(
                [
                  if (r['phone_tail'] != null) '…${r['phone_tail']}',
                  switch (r['certificate']) {
                        'issued' => l.certIssued,
                        'missing_number' => l.certMissingNumber,
                        _ => null,
                      } ??
                      '',
                ].where((e) => e.isNotEmpty).join(' · '),
              );
              Widget mark(Map r) => SegmentedButton<String>(
                showSelectedIcon: false,
                emptySelectionAllowed: true,
                segments: [
                  ButtonSegment(
                    value: 'visited',
                    icon: const Icon(Icons.check, key: Key('v')),
                    tooltip: l.attendanceVisited,
                  ),
                  ButtonSegment(
                    value: 'missed',
                    icon: const Icon(Icons.close),
                    tooltip: l.attendanceMissed,
                  ),
                ],
                selected: {
                  if (r['status'] == 'visited' ||
                      r['status'] == 'missed')
                    r['status'] as String,
                },
                onSelectionChanged:
                    !canMark || r['status'] == 'repeatedly'
                    ? null
                    : (v) => _mark(
                        r['user_id'] as int,
                        v.isEmpty ? 'wait' : v.first,
                      ),
              );
              final compact = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) < 300;
              return ListView(
                children: [
                  ListTile(
                    title: Text(
                      (d['seminar'] as Map)['title'] as String,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (!canMark && (d['seminar'] as Map)['roster_hidden'] != true)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        l.teacherMarkLocked,
                        key: const Key('mark-locked'),
                      ),
                    ),
                  for (final r in rows) ...[
                    ListTile(
                      key: Key('student:${r['user_id']}'),
                      leading: UserAvatar(name: r['name'] as String, url: r['photo_url'] as String?),
                      title: Text(r['name'] as String),
                      subtitle: compact
                          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [details(r), const SizedBox(height: 4), mark(r)])
                          : details(r),
                      trailing: compact ? null : mark(r),
                    ),
                    if (days.length > 1)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Wrap(
                          spacing: 6,
                          children: [
                            for (final day in days)
                              Builder(
                                builder: (context) {
                                  final marks = {
                                    for (final m
                                        in (r['days'] as List).cast<Map>())
                                      m['date'] as String: m['present'] as bool,
                                  };
                                  final current = marks[day];
                                  return ActionChip(
                                    key: Key('day:${r['user_id']}:$day'),
                                    avatar: Icon(
                                      current == null
                                          ? Icons.remove
                                          : (current
                                                ? Icons.check
                                                : Icons.close),
                                      size: 16,
                                    ),
                                    label: Text(
                                      DateFormat('dd.MM')
                                          .format(DateTime.parse(day)),
                                    ),
                                    onPressed:
                                        !canMark || day.compareTo(today) > 0
                                        ? null
                                        : () => _markDay(
                                            r['user_id'] as int,
                                            day,
                                            current,
                                          ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    for (final e in exams)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e['name'] as String, style: Theme.of(context).textTheme.bodySmall),
                            SegmentedButton<String>(
                              key: Key('exam:${r['user_id']}:${e['id']}'),
                              showSelectedIcon: false,
                              emptySelectionAllowed: true,
                              segments: [
                                ButtonSegment(value: 'passed', label: Text(l.examPassed)),
                                ButtonSegment(value: 'failed', label: Text(l.examFailed)),
                              ],
                              selected: {
                                if (((r['exam_results'] as Map)['${e['id']}'] as Map?)?['status'] case final String st when st == 'passed' || st == 'failed') st,
                              },
                              onSelectionChanged: !canMark
                                  ? null
                                  : (v) => _examResult(r['user_id'] as int, e['id'] as int, v.isEmpty ? 'pending' : v.first),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
    );
  }
}


final _teacherAssignmentsProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, int>(
  (ref, id) => ref.watch(apiProvider).getList('/teacher/seminars/$id/assignments'),
);

/// Задания семинара: список со счётчиком выполнивших, создание и удаление.
class TeacherAssignmentsScreen extends ConsumerWidget {
  const TeacherAssignmentsScreen({super.key, required this.id});
  final int id;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final title = TextEditingController();
    final body = TextEditingController();
    String? due;
    PickedFile? file;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(l.assignmentsNew),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(key: const Key('assignment-title'), controller: title, maxLength: 160, onChanged: (_) => setS(() {}), decoration: InputDecoration(labelText: l.assignmentsName)),
              TextField(key: const Key('assignment-body'), controller: body, maxLength: 4000, minLines: 2, maxLines: 6, decoration: InputDecoration(labelText: l.assignmentsDescription)),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const Key('assignment-due'),
                  icon: const Icon(Icons.event),
                  label: Text(due == null ? l.assignmentsPickDue : '${l.assignmentsDueLabel}: ${fmtDue(ctx, due!)}'),
                  onPressed: () async {
                    final now = DateTime.now();
                    final d = await showDatePicker(context: ctx, initialDate: now, firstDate: now, lastDate: now.add(const Duration(days: 730)));
                    if (d != null) setS(() => due = DateFormat('yyyy-MM-dd').format(d));
                  },
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const Key('assignment-attach'),
                  icon: const Icon(Icons.attach_file),
                  label: Text(file?.name ?? l.assignmentAttach),
                  onPressed: () async {
                    final f = await ref.read(filePickProvider)(const ['pdf', 'png', 'jpg', 'jpeg', 'docx']);
                    if (f != null) setS(() => file = f);
                  },
                ),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(key: const Key('assignment-create'), onPressed: title.text.trim().isEmpty ? null : () => Navigator.pop(ctx, true), child: Text(l.assignmentsCreate)),
          ],
        ),
      ),
    );
    final t = title.text.trim();
    final b = body.text.trim();
    if (ok != true || t.isEmpty || !context.mounted) return;
    try {
      final path = '/teacher/seminars/$id/assignments';
      if (file case final f?) {
        await ref.read(apiProvider).postFile(path, field: 'file', filename: f.name, bytes: f.bytes, fields: {'title': t, if (b.isNotEmpty) 'body': b, 'due_on': ?due});
      } else {
        await ref.read(apiProvider).post(path, {'title': t, if (b.isNotEmpty) 'body': b, 'due_on': ?due});
      }
      ref.invalidate(_teacherAssignmentsProvider(id));
    } on ApiException {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.assignmentsFailed)));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Map a) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.assignmentsDelete),
        content: Text(l.assignmentsDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(key: const Key('assignment-delete-confirm'), onPressed: () => Navigator.pop(ctx, true), child: Text(l.assignmentsDelete)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(apiProvider).delete('/teacher/assignments/${a['id']}');
      ref.invalidate(_teacherAssignmentsProvider(id));
    } on ApiException {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.assignmentsFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.assignmentsTitle)),
      floatingActionButton: FloatingActionButton(key: const Key('assignment-add'), tooltip: l.assignmentsNew, onPressed: () => _create(context, ref), child: const Icon(Icons.add)),
      body: ref.watch(_teacherAssignmentsProvider(id)).when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(_teacherAssignmentsProvider(id))),
            data: (items) => items.isEmpty
                ? Center(child: Text(l.assignmentsEmpty, key: const Key('t-assignments-empty')))
                : ListView(children: [
                    for (final a in items)
                      ListTile(
                        key: Key('tassignment:${a['id']}'),
                        title: Text(a['title'] as String),
                        subtitle: Text([
                          '${l.assignmentsDoneLabel}: ${a['done']}/${a['participants']}',
                          if (a['due_on'] != null) '${l.assignmentsDueLabel}: ${fmtDue(context, a['due_on'] as String)}',
                        ].join(' · ')),
                        onTap: () => context.push('/teacher/assignment/${a['id']}/feedback'),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(key: Key('tassignment-fb:${a['id']}'), tooltip: l.feedbackTitle, icon: const Icon(Icons.rate_review_outlined), onPressed: () => context.push('/teacher/assignment/${a['id']}/feedback')),
                          IconButton(key: Key('tassignment-del:${a['id']}'), tooltip: l.assignmentsDelete, icon: const Icon(Icons.delete_outline), onPressed: () => _delete(context, ref, a)),
                        ]),
                      ),
                  ]),
          ),
    );
  }
}


final _teacherFeedbackProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, int>(
  (ref, aid) => ref.watch(apiProvider).getList('/teacher/assignments/$aid/feedback'),
);

/// Коментарі викладача студентам до завдання (M11-6): хто виконав, що вже написано; тап — написати або змінити.
class TeacherFeedbackScreen extends ConsumerWidget {
  const TeacherFeedbackScreen({super.key, required this.assignmentId});
  final int assignmentId;

  Future<void> _edit(BuildContext context, WidgetRef ref, Map<String, dynamic> p) async {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: (p['feedback'] as String?) ?? '');
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(p['name'] as String),
        content: TextField(key: const Key('feedback-text'), controller: ctrl, maxLength: 1000, minLines: 3, maxLines: 6, autofocus: true, decoration: InputDecoration(labelText: l.feedbackHint)),
        actions: [
          if (p['feedback'] != null) TextButton(key: const Key('feedback-remove'), onPressed: () => Navigator.pop(ctx, 'remove'), child: Text(l.feedbackRemove)),
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(key: const Key('feedback-save'), onPressed: () => Navigator.pop(ctx, 'save'), child: Text(l.save)),
        ],
      ),
    );
    final text = ctrl.text.trim(); // контролер не знищуємо вручну: діалог ще програє анімацію закриття
    if (action == null) return;
    final path = '/teacher/assignments/$assignmentId/feedback/${p['user_id']}';
    try {
      if (action == 'remove' || text.isEmpty) {
        await ref.read(apiProvider).delete(path);
      } else {
        await ref.read(apiProvider).put(path, {'body': text});
      }
      ref.invalidate(_teacherFeedbackProvider(assignmentId));
    } on ApiException {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.feedbackFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.feedbackTitle)),
      body: ref.watch(_teacherFeedbackProvider(assignmentId)).when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(_teacherFeedbackProvider(assignmentId))),
            data: (items) => ListView(children: [
              for (final p in items)
                ListTile(
                  key: Key('fb-user:${p['user_id']}'),
                  leading: Icon(p['done'] == true ? Icons.check_circle : Icons.radio_button_unchecked, color: p['done'] == true ? Theme.of(context).colorScheme.secondary : null),
                  title: Text(p['name'] as String),
                  subtitle: Text((p['feedback'] as String?) ?? l.feedbackNone),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _edit(context, ref, p),
                ),
            ]),
          ),
    );
  }
}

final _teacherMaterialsProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/teacher/materials'));

/// Загрузки преподавателя: PDF или изображение уходит на проверку администратору, ниже виден статус.
class TeacherMaterialsScreen extends ConsumerWidget {
  const TeacherMaterialsScreen({super.key});

  Future<void> _upload(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final file = await ref.read(filePickProvider)(const ['pdf', 'png', 'jpg', 'jpeg']);
    if (file == null || !context.mounted) return;
    final dot = file.name.lastIndexOf('.');
    final title = TextEditingController(text: dot > 0 ? file.name.substring(0, dot) : file.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.teacherMaterialUpload),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(file.name, style: Theme.of(ctx).textTheme.bodySmall),
          TextField(key: const Key('material-title'), controller: title, maxLength: 191, decoration: InputDecoration(labelText: l.teacherMaterialTitle)),
          Text(l.teacherMaterialHint, style: Theme.of(ctx).textTheme.bodySmall),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(key: const Key('material-send'), onPressed: () => Navigator.pop(ctx, true), child: Text(l.teacherMaterialUpload)),
        ],
      ),
    );
    final t = title.text.trim();
    if (ok != true || t.isEmpty || !context.mounted) return;
    String msg;
    try {
      await ref.read(apiProvider).postFile('/teacher/materials', field: 'file', filename: file.name, bytes: file.bytes, fields: {'title': t});
      ref.invalidate(_teacherMaterialsProvider);
      msg = l.teacherMaterialSent;
    } on ApiException catch (e) {
      msg = e.status == 429 ? l.teacherMaterialLimit : l.teacherMaterialFailed;
    }
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    String status(String s) => switch (s) {
          'published' => l.teacherMaterialStatusPublished,
          'review' => l.teacherMaterialStatusReview,
          _ => l.teacherMaterialStatusDraft,
        };
    return Scaffold(
      appBar: AppBar(title: Text(l.teacherMaterials)),
      floatingActionButton: FloatingActionButton(key: const Key('material-add'), tooltip: l.teacherMaterialUpload, onPressed: () => _upload(context, ref), child: const Icon(Icons.upload_file)),
      body: ref.watch(_teacherMaterialsProvider).when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(_teacherMaterialsProvider)),
            data: (items) => items.isEmpty
                ? Center(child: Text(l.teacherMaterialsEmpty, key: const Key('materials-empty')))
                : ListView(children: [
                    for (final m in items)
                      ListTile(
                        key: Key('tmaterial:${m['id']}'),
                        leading: Icon(m['type'] == 'image' ? Icons.image_outlined : Icons.description_outlined),
                        title: Text(m['title'] as String),
                        subtitle: Text(status(m['status'] as String)),
                      ),
                  ]),
          ),
    );
  }
}


/// Код самоотметки на сегодня: крупно, с обратным отсчётом; после смены обновляется сам.
class AttendanceCodeScreen extends ConsumerStatefulWidget {
  const AttendanceCodeScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<AttendanceCodeScreen> createState() => _AttendanceCodeState();
}

class _AttendanceCodeState extends ConsumerState<AttendanceCodeScreen> {
  Map<String, dynamic>? _data;
  bool _notToday = false;
  Object? _error;
  bool _failed = false;
  int _left = 0;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    _tick?.cancel();
    try {
      final d = await ref.read(apiProvider).post('/teacher/seminars/${widget.id}/attendance-code');
      if (!mounted) return;
      final end = DateTime.parse(d['expires_at'] as String);
      setState(() {
        _data = d;
        _failed = false;
        _notToday = false;
        _left = end.difference(DateTime.now()).inSeconds.clamp(1, 60);
      });
      _tick = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        if (_left <= 1) {
          t.cancel();
          _load();
        } else {
          setState(() => _left--);
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _data = null;
        _notToday = e.code == 'attendance.code_not_today';
        _failed = !_notToday;
        _error = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final code = _data?['code'] as String?;
    return Scaffold(
      appBar: AppBar(title: Text(l.attendanceCodeTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: code != null
              ? Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(l.attendanceCodeHint, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  QrView(attendanceQrData(code), key: const Key('attendance-qr')),
                  const SizedBox(height: 16),
                  Text('${code.substring(0, 3)} ${code.substring(3)}', key: const Key('attendance-code'), style: Theme.of(context).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 4)),
                  const SizedBox(height: 16),
                  Text(l.attendanceCodeExpires(_left)),
                ])
              : _notToday
                  ? Text(l.attendanceCodeNotToday, key: const Key('attendance-code-not-today'), textAlign: TextAlign.center)
                  : _failed
                      ? RetryView(error: _error!, onRetry: _load)
                      : const CircularProgressIndicator(),
        ),
      ),
    );
  }
}

const _announceLangs = {'uk': 'Українська', 'ru': 'Русский', 'bg': 'Български', 'en': 'English', 'cs': 'Čeština', 'pl': 'Polski'};

/// Объявление (семинара или группы): заголовок и текст на одном или нескольких языках,
/// каждый получатель видит текст на языке своего профиля (запасной: английский, затем любой заполненный).
Future<void> announceDialog(BuildContext context, WidgetRef ref, String path) async {
  final l = AppLocalizations.of(context);
  final titles = {for (final k in _announceLangs.keys) k: TextEditingController()};
  final bodies = {for (final k in _announceLangs.keys) k: TextEditingController()};
  var lang = _announceLangs.keys.contains(Localizations.localeOf(context).languageCode) ? Localizations.localeOf(context).languageCode : 'uk';
  final send = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: Text(l.teacherAnnounce),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Wrap(spacing: 6, children: [
              for (final e in _announceLangs.entries)
                ChoiceChip(
                  key: Key('announce-lang:${e.key}'),
                  label: Text(e.key.toUpperCase()),
                  tooltip: e.value,
                  selected: lang == e.key,
                  avatar: titles[e.key]!.text.trim().isNotEmpty && bodies[e.key]!.text.trim().isNotEmpty ? const Icon(Icons.check, size: 16) : null,
                  onSelected: (_) => setS(() => lang = e.key),
                ),
            ]),
            TextField(key: Key('announce-title:$lang'), controller: titles[lang], maxLength: 120, decoration: InputDecoration(labelText: l.teacherAnnounceTitle)),
            TextField(key: Key('announce-body:$lang'), controller: bodies[lang], maxLength: 2000, minLines: 3, maxLines: 6, decoration: InputDecoration(labelText: l.teacherAnnounceBody)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(key: const Key('announce-send'), onPressed: () => Navigator.pop(ctx, true), child: Text(l.teacherAnnounceSend)),
        ],
      ),
    ),
  );
  // В отправку идут только языки, где заполнены и заголовок, и текст.
  final t = <String, String>{};
  final b = <String, String>{};
  for (final k in _announceLangs.keys) {
    final tt = titles[k]!.text.trim();
    final bb = bodies[k]!.text.trim();
    if (tt.isNotEmpty && bb.isNotEmpty) {
      t[k] = tt;
      b[k] = bb;
    }
  }
  // Контроллеры не освобождаем вручную: анимация закрытия диалога ещё строит поля; без слушателей их соберёт GC.
  if (send != true || t.isEmpty || !context.mounted) return;
  String msg;
  try {
    await ref.read(apiProvider).post(path, {'title': t, 'body': b});
    msg = l.teacherAnnounceSent;
  } on ApiException catch (e) {
    msg = e.status == 429 ? l.teacherAnnounceLimit : l.teacherAnnounceFailed;
  }
  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}
