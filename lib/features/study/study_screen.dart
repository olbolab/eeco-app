import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap.dart';
import '../../core/retry_view.dart';
import '../../core/location.dart';
import '../../core/session.dart';
import '../../core/api.dart';
import '../assignments/assignments_screen.dart' show assignmentsProvider;
import '../pages/pages_screen.dart' show menuPagesProvider;
import '../quizzes/quizzes_screen.dart' show quizzesProvider;
import '../certificates/certificate_screen.dart';

import 'package:go_router/go_router.dart';

import '../../core/qr.dart';
import '../../l10n/app_localizations.dart';
import '../groups/groups_screens.dart' show myGroupsProvider;
import '../library/group_materials.dart';
import '../seminars/seminar_filters.dart' show seminarTypeLabel;
import '../../core/skeleton.dart';

String fmtHours(num n) =>
    n % 1 == 0 ? n.toInt().toString() : n.toStringAsFixed(1);

final studyProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(apiProvider).getMap('/me/study'),
);

class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(title: Text(l.studyTitle)),
      body: ref
          .watch(studyProvider)
          .when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(studyProvider)),
            data: (d) {
              final items = (d['items'] as List).cast<Map>();
              final level = d['level'] as int;
              final from = d['hours_counting_from'] as String?;
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(studyProvider),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Номер рівня показуємо, лише коли він > 0. Рівень у схованій позиції програми (директор 24.12.2026)
                            // дає номер 0: тоді рядок не показуємо, назву рівня видно на картці програми нижче.
                            if (levelTitle(level, d['level_display'] as int?, l) case final title?) ...[
                              Text(
                                title,
                                key: const Key('study-level'),
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(color: Theme.of(context).colorScheme.primary),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              l.studyHours(fmtHours(d['hours_total'] as num)),
                              key: const Key('study-hours'),
                            ),
                            if (from != null)
                              Text(
                                l.studyCountingFrom(
                                  DateFormat.yMMMd(loc)
                                      .format(DateTime.parse(from)),
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (d['card'] case final Map card) ...[
                      const SizedBox(height: _gap),
                      _Card(card: card, program: d['program'] as Map?),
                      if (d['program'] case final Map pr when (pr['diploma'] as List?)?.isNotEmpty == true) ...[
                        const SizedBox(height: _gap),
                        _Diploma(pr),
                      ],
                      if (card['graduate'] case final Map g when g['is_graduate'] == true) ...[
                        const SizedBox(height: _gap),
                        _Graduate(g),
                      ],
                    ],
                    if (d['card'] case final Map card when card['city'] != null || card['country'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: _gap),
                        child: Card(
                          child: ListTile(
                            key: const Key('study-place'),
                            leading: const Icon(Icons.place_outlined),
                            title: Text(l.studyPlace([card['country'], card['city']].whereType<Object>().join(', '))),
                          ),
                        ),
                      ),
                    if (d['plan'] case final Map plan) Padding(padding: const EdgeInsets.only(top: _gap), child: _Plan(plan)),
                    const SizedBox(height: _gap),
                    _checkInCard(context, ref, l),
                    ..._groupMaterials(context, ref, l),
                    ..._assignments(context, ref, l),
                    ..._quizzes(context, ref, l),
                    ..._educationProgram(context, ref),
                    ..._certs(context, ref, l),
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(l.studyEmpty)),
                      ),
                    for (final i in items) _Item(i, loc),
                  ],
                ),
              );
            },
          ),
    );
  }
}

/// Единый вертикальный отступ между всеми карточками экрана.
const double _gap = 8;

class _Spaced extends StatelessWidget {
  const _Spaced(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: _gap), child: child);
}

/// Самоотметка присутствия: студент вводит код, который показывает преподаватель.
Widget _checkInCard(BuildContext context, WidgetRef ref, AppLocalizations l) => _Spaced(Card(
      child: ListTile(
        key: const Key('study-checkin'),
        leading: Icon(Icons.how_to_reg_outlined, color: Theme.of(context).colorScheme.primary),
        title: Text(l.attendanceCheckIn),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _checkIn(context, ref, l),
      ),
    ));

Future<void> _checkIn(BuildContext context, WidgetRef ref, AppLocalizations l) async {
  final code = TextEditingController();
  var scanned = false;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.attendanceCheckIn),
      content: TextField(
        key: const Key('checkin-code'),
        controller: code,
        autofocus: true,
        maxLength: 6,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: l.attendanceCodeField, helperText: l.attendanceCheckInHint, helperMaxLines: 3),
      ),
      actions: [
        OutlinedButton.icon(
          key: const Key('checkin-scan'),
          icon: const Icon(Icons.qr_code_scanner),
          label: Text(l.attendanceScanQr),
          onPressed: () {
            scanned = true;
            Navigator.pop(ctx, true);
          },
        ),
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        FilledButton(key: const Key('checkin-send'), onPressed: () => Navigator.pop(ctx, true), child: Text(l.attendanceCheckIn)),
      ],
    ),
  );
  var value = code.text.trim();
  if (ok != true || !context.mounted) return;
  if (scanned) {
    final raw = await ref.read(qrScanProvider)(context);
    if (raw == null || !context.mounted) return;
    final fromQr = attendanceCodeFromQr(raw);
    if (fromQr == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.attendanceCodeInvalid)));
      return;
    }
    value = fromQr;
  }
  if (value.length != 6) return;
  String msg;
  Future<void> send([GeoPoint? at]) => ref.read(apiProvider).post('/me/attendance/code', {'code': value, if (at != null) ...{'lat': at.lat, 'lng': at.lng}});
  try {
    try {
      await send();
    } on ApiException catch (e) {
      if (e.code != 'attendance.location_required') rethrow;
      // Коледж увімкнув геоперевірку: просимо місце лише зараз і повторюємо відмітку з координатами.
      final at = await ref.read(locationProvider)();
      if (at == null) {
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.attendanceLocationDenied)));
        return;
      }
      await send(at);
    }
    ref.invalidate(studyProvider);
    msg = l.attendanceCheckInOk;
  } on ApiException catch (e) {
    msg = switch (e.code) {
      'attendance.already_marked' => l.attendanceCodeAlready,
      'attendance.too_far' => l.attendanceTooFar,
      _ => e.status == 422 ? l.attendanceCodeInvalid : l.attendanceCodeFailed,
    };
  }
  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

/// «Матеріали групи»: видно лише учасникам навчальних груп.
List<Widget> _groupMaterials(BuildContext context, WidgetRef ref, AppLocalizations l) {
  if (ref.watch(bootstrapProvider).asData?.value.stateOf('groups') == 'off') return const [];
  final groups = ref.watch(myGroupsProvider).asData?.value['data'] as List?;
  if (groups == null || groups.isEmpty) return const [];
  return [
    _Spaced(Card(
      child: ListTile(
        key: const Key('study-group-materials'),
        leading: Icon(Icons.folder_shared_outlined, color: Theme.of(context).colorScheme.primary),
        title: Text(l.studyGroupMaterials),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GroupMaterialsScreen())),
      ),
    )),
  ];
}

/// Етап навчання й що ще потрібно для диплома: семінари, години, іспити, захист (відповідь директора 31.12.2026).
class _Diploma extends StatelessWidget {
  const _Diploma(this.program);
  final Map program;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stage = switch (program['stage']) {
      'seminars_done' => l.diplomaStageSeminarsDone,
      'admitted' => l.diplomaStageAdmitted,
      'graduated' => l.diplomaStageGraduate,
      _ => l.diplomaStageStudent,
    };
    final names = {
      'seminars': l.diplomaSeminars,
      'hours_total': l.diplomaHoursTotal,
      'practice': l.hoursPractice,
      'supervision': l.hoursSupervision,
      'self_practice': l.hoursSelfPractice,
      'diploma': l.hoursDiploma,
      'exams': l.diplomaExams,
      'defense': l.diplomaDefense,
    };
    return Card(
      key: const Key('study-diploma'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(stage, key: const Key('study-stage'), style: Theme.of(context).textTheme.titleMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(l.diplomaTitle, style: Theme.of(context).textTheme.bodySmall),
          ),
          for (final i in (program['diploma'] as List).cast<Map>())
            ListTile(
              key: Key('diploma:${i['key']}'),
              dense: true,
              leading: Icon(i['ok'] == true ? Icons.check_circle : Icons.radio_button_unchecked),
              title: Text('${names[i['key']] ?? i['key']}'),
              trailing: i['need'] == null
                  ? null
                  : Text(
                      i['key'] == 'seminars'
                          ? '${fmtHours(i['have'] as num)} / ${fmtHours(i['need'] as num)}'
                          : l.studyHoursOf(fmtHours(i['have'] as num), fmtHours(i['need'] as num)),
                    ),
            ),
        ]),
      ),
    );
  }
}

/// Семінари програми за рівнями: пройдено / заплановано / не розпочато (M5-1). Сервер віддає всі рівні (`levels`),
/// старіша відповідь містить лише наступний рівень.
class _Plan extends StatelessWidget {
  const _Plan(this.plan);
  final Map plan;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final levels = plan['levels'] is List && (plan['levels'] as List).isNotEmpty ? (plan['levels'] as List).cast<Map>() : [plan];
    return Card(
      key: const Key('study-plan'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final lv in levels) ...[
            Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Text(l.studyPlanTitle('${lv['level_display'] ?? lv['level']}'), style: Theme.of(context).textTheme.titleSmall)),
            for (final i in (lv['items'] as List).cast<Map>())
              ListTile(
                key: Key(levels.length > 1 ? 'plan:${lv['level']}:${i['title'] ?? i['type']}' : 'plan:${i['title'] ?? i['type']}'),
                dense: true,
                leading: Icon(switch (i['state']) { 'done' => Icons.check_circle, 'planned' => Icons.event, _ => Icons.radio_button_unchecked }),
                title: Text(i['title'] != null ? '${i['title']}' : seminarTypeLabel(l, '${i['type']}')),
                subtitle: Text(switch (i['state']) { 'done' => l.planDone, 'planned' => l.planPlanned, _ => l.planNotStarted }),
              ),
          ],
        ]),
      ),
    );
  }
}

/// Вход в задания викладачів: карточка видна, только если у студента есть хоть одно задание.
List<Widget> _assignments(BuildContext context, WidgetRef ref, AppLocalizations l) {
  final items = ref.watch(assignmentsProvider).asData?.value ?? const [];
  if (items.isEmpty) return const [];
  final open = items.where((a) => a['done'] != true).length;
  return [
    _Spaced(Card(
      child: ListTile(
        key: const Key('study-assignments'),
        leading: Icon(Icons.assignment_outlined, color: Theme.of(context).colorScheme.primary),
        title: Text(l.assignmentsTitle),
        subtitle: Text('${l.assignmentsDoneLabel}: ${items.length - open}/${items.length}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/assignments').then((_) => ref.invalidate(assignmentsProvider)),
      ),
    )),
  ];
}

/// Вхід у сторінку «Освітня програма» (вільна сторінка з адмінки): картка видна, лише коли сторінка опублікована й є в списку сторінок.
List<Widget> _educationProgram(BuildContext context, WidgetRef ref) {
  const slug = 'education-program';
  final pages = ref.watch(menuPagesProvider).asData?.value ?? const [];
  final page = pages.where((p) => p.slug == slug).firstOrNull;
  if (page == null) return const [];
  return [
    _Spaced(Card(
      child: ListTile(
        key: const Key('study-education-program'),
        leading: Icon(Icons.school_outlined, color: Theme.of(context).colorScheme.primary),
        title: Text(page.title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/pages/$slug'),
      ),
    )),
  ];
}

/// Вхід в онлайн-тести: картка видна, лише коли сервер віддає хоча б один тест (модуль вимкнений → список порожній).
List<Widget> _quizzes(BuildContext context, WidgetRef ref, AppLocalizations l) {
  final items = ref.watch(quizzesProvider).asData?.value ?? const [];
  if (items.isEmpty) return const [];
  return [
    _Spaced(Card(
      child: ListTile(
        key: const Key('study-quizzes'),
        leading: Icon(Icons.quiz_outlined, color: Theme.of(context).colorScheme.primary),
        title: Text(l.quizzesTitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/quizzes').then((_) => ref.invalidate(quizzesProvider)),
      ),
    )),
  ];
}

List<Widget> _certs(BuildContext context, WidgetRef ref, AppLocalizations l) {
  final certs = ref.watch(myCertificatesProvider).asData?.value ?? const [];
  if (certs.isEmpty) return const [];
  return [
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        l.myCertificates,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
    for (final c in certs)
      _Spaced(Card(
        child: ListTile(
          key: Key('cert:${c['id']}'),
          leading: Icon(Icons.workspace_premium, color: Theme.of(context).colorScheme.primary),
          title: Text(c['title'] as String),
          subtitle: Text(l.studyCertificate(c['number'] as String)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/certificate/${c['id']}'),
        ),
      )),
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
    final date = i['starts_at'] == null
        ? null
        : DateFormat.yMMMd(loc)
              .format(DateTime.parse(i['starts_at'] as String).toLocal());
    final archive = i['archive'] == true;
    final parts = [
      status,
      ?date,
      if (i['city'] case final String city) city,
      ?(i['hours'] == null
          ? null
          : l.studyHoursDone(fmtHours(num.tryParse('${i['hours']}') ?? 0))),
      if (archive) l.studyArchive,
      if (i['uncounted'] == true) l.studyHoursPending,
    ];
    return Opacity(
      opacity: archive ? 0.6 : 1,
      child: _Spaced(Card(
        child: ListTile(
          key: Key('study:${i['seminar_id']}'),
          leading: Icon(
            i['status'] == 'visited'
                ? Icons.check_circle
                : (i['status'] == 'missed'
                      ? Icons.cancel_outlined
                      : Icons.event),
          ),
          title: Text(i['title'] as String),
          subtitle: Text(
            [
              parts.join(' · '),
              if (i['certificate'] != null)
                l.studyCertificate(i['certificate'] as String),
            ].join('\n'),
          ),
          isThreeLine: i['certificate'] != null,
        ),
      )),
    );
  }
}

/// Освітня карта: програма, рівень і години за категоріями проти норм програми.
class _Card extends StatelessWidget {
  const _Card({required this.card, required this.program});
  final Map card;
  final Map? program;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hours = card['hours'] as Map;
    final cats = (hours['categories'] as Map).cast<String, dynamic>();
    final names = {
      'theory': l.hoursTheory,
      'practice': l.hoursPractice,
      'supervision': l.hoursSupervision,
      'self_practice': l.hoursSelfPractice,
      'diploma': l.hoursDiploma,
      'unclassified': l.hoursUnclassified,
    };
    final overall = (hours['percent'] as num?)?.toDouble();
    final level = (program?['level'] as Map?)?['name'];
    // Нічого показувати (немає програми, прогресу, іспитів і годин за категоріями) — не малюємо порожню картку.
    final hasRows = cats.values.any(
      (v) => ((v as Map)['done'] as num) > 0 || v['norm'] != null,
    );
    if (program == null &&
        overall == null &&
        (card['exams'] as List? ?? const []).isEmpty &&
        !hasRows) {
      return const SizedBox.shrink();
    }
    return Card(
      key: const Key('edu-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (program != null)
              Text(
                [program!['name'], ?level].join(' · '),
                key: const Key('edu-program'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            if (overall != null) ...[
              const SizedBox(height: 12),
              Text(l.studyProgress),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                key: const Key('edu-overall'),
                value: overall / 100,
              ),
              const SizedBox(height: 2),
              Text(
                l.studyHoursOf(
                  fmtHours(hours['total_done'] as num),
                  fmtHours((program!['norms'] as Map)['total'] as num),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            // Додаткові семінари стоять окремо від програми; старий сервер поля не віддає.
            if (((hours['additional_hours'] as num?) ?? 0) > 0) ...[
              const SizedBox(height: 8),
              Text(
                l.studyAdditionalHours(
                  fmtHours(hours['additional_hours'] as num),
                ),
                key: const Key('edu-additional-hours'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if ((card['exams'] as List? ?? const []).isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.studyExams, style: Theme.of(context).textTheme.titleSmall),
              for (final ex in (card['exams'] as List).cast<Map>())
                ListTile(
                  key: Key('exam:${ex['id']}'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(ex['name'] as String),
                  subtitle: ex['topic'] == null ? null : Text(ex['topic'] as String),
                  trailing: Text(
                    [
                      switch (ex['status']) {
                        'passed' => l.examPassed,
                        'failed' => l.examFailed,
                        'pending' => l.examPending,
                        _ => l.examNone,
                      },
                      if (ex['score'] != null) fmtHours(ex['score'] as num),
                    ].join(' · '),
                  ),
                ),
            ],
            const SizedBox(height: 8),
            for (final e in cats.entries)
              if ((e.value['done'] as num) > 0 || e.value['norm'] != null)
                _Row(name: names[e.key] ?? e.key, v: e.value as Map),
            if ((hours['by_year'] as List? ?? const []).isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.hoursByYear, style: Theme.of(context).textTheme.titleSmall),
              for (final y in (hours['by_year'] as List).cast<Map>())
                Padding(
                  key: Key('hours-year:${y['year']}'),
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('${y['year']}: ${fmtHours(y['hours'] as num)}'),
                ),
            ],
            if ((hours['by_direction'] as List? ?? const []).length > 1 || ((hours['by_direction'] as List? ?? const []).isNotEmpty && (hours['by_direction'] as List).first['direction'] != null)) ...[
              const SizedBox(height: 12),
              Text(l.hoursByDirection, style: Theme.of(context).textTheme.titleSmall),
              for (final d in (hours['by_direction'] as List).cast<Map>())
                Padding(
                  key: Key('hours-dir:${d['direction'] ?? 'none'}'),
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('${switch (d['direction']) { 'osteopathy' => l.dirOsteopathy, 'acupuncture' => l.dirAcupuncture, _ => l.hoursNoDirection }}: ${fmtHours(d['hours'] as num)}'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.name, required this.v});
  final String name;
  final Map v;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final norm = v['norm'] as num?;
    final done = fmtHours(v['done'] as num);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(name)),
              Text(
                norm == null
                    ? l.studyHoursDone(done)
                    : l.studyHoursOf(done, fmtHours(norm)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          if (norm != null)
            LinearProgressIndicator(value: ((v['percent'] as num?) ?? 0) / 100),
        ],
      ),
    );
  }
}

/// Блок випускника (M3-11): рік випуску, сертифікати й вхід у курси підвищення кваліфікації.
class _Graduate extends StatelessWidget {
  const _Graduate(this.g);
  final Map g;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final year = g['year'];
    final courses = (g['courses_available'] as num?)?.toInt() ?? 0;
    final certs = (g['certificates'] as num?)?.toInt() ?? 0;
    return Card(
      key: const Key('graduate-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.workspace_premium_outlined, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(year == null ? l.graduateTitle : l.graduateYear(year.toString()), style: Theme.of(context).textTheme.titleMedium)),
          ]),
          if (g['program'] != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(g['program'].toString())),
          if (certs > 0) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.graduateCertificates(certs))),
          if (courses > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('graduate-courses'),
                onPressed: () => context.push('/courses?audience=alumni'),
                icon: const Icon(Icons.play_lesson_outlined, size: 18),
                label: Text(l.alumniCoursesTitle),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Заголовок рівня: «Рівень N», «Рівня поки немає» або null, коли номер рівня не визначено (схована позиція).
String? levelTitle(int level, int? display, AppLocalizations l) {
  if (level <= 0) return l.studyLevelNone;
  final shown = display ?? level;
  return shown > 0 ? l.studyLevel(shown) : null;
}
