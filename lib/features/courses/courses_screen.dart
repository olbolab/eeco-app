import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/locale.dart';
import '../../core/mini_markdown.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../core/retry_view.dart';
import '../../core/queued_notice.dart';
import '../../l10n/app_localizations.dart';
import '../library/lock_text.dart';
import '../library/library_screen.dart';
import '../seminars/seminars.dart' show urlOpenerProvider;
import '../../core/skeleton.dart';

final coursesProvider = FutureProvider.autoDispose((ref) {
  final lang = ref.watch(localeProvider).languageCode;
  return ref.watch(apiProvider).getList('/courses?lang=$lang');
});

/// Курси підвищення кваліфікації для випускників.
final alumniCoursesProvider = FutureProvider.autoDispose((ref) {
  final lang = ref.watch(localeProvider).languageCode;
  return ref.watch(apiProvider).getList('/courses?lang=$lang&audience=alumni');
});

final courseProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, int>((ref, id) {
  final lang = ref.watch(localeProvider).languageCode;
  return ref.watch(apiProvider).getMap('/courses/$id?lang=$lang');
});

final lessonProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, ({int course, int lesson})>((ref, k) {
  final lang = ref.watch(localeProvider).languageCode;
  return ref.watch(apiProvider).getMapFresh('/courses/${k.course}/lessons/${k.lesson}?lang=$lang');
});

String _lockText(AppLocalizations l, String? reason, [Object? params]) => switch (reason) {
      'course.role_required' => l.courseLockRole,
      'course.level_required' => params is Map && params['required_level'] is int ? levelLockText(l, params['required_level'] as int) : l.courseLockLevel,
      'course.branch_required' => l.courseLockBranch,
      _ => l.courseLockedGeneric,
    };

/// Список онлайн-курсів: прогрес за обовʼязковими уроками; закриті курси показані з причиною.
class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key, this.alumni = false});
  final bool alumni;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final provider = alumni ? alumniCoursesProvider : coursesProvider;
    return Scaffold(
      appBar: AppBar(title: Text(alumni ? l.alumniCoursesTitle : l.coursesTitle)),
      body: ref.watch(provider).when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(provider)),
            data: (items) => items.isEmpty
                ? Center(child: Text(l.coursesEmpty, key: const Key('courses-empty')))
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(provider),
                    child: ListView(padding: const EdgeInsets.all(16), children: [
                      for (final c in items)
                        Card(
                          child: ListTile(
                            key: Key('course:${c['id']}'),
                            contentPadding: const EdgeInsets.all(16),
                            enabled: c['locked'] != true,
                            leading: Icon(c['locked'] == true ? Icons.lock_outline : Icons.school_outlined, color: Theme.of(context).colorScheme.primary),
                            title: Text(c['title'] as String),
                            subtitle: c['locked'] == true
                                ? Text(_lockText(l, c['lock_reason'] as String?, c['lock_params']))
                                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    if (c['description'] != null) Text(c['description'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 8),
                                    LinearProgressIndicator(value: ((c['progress']['percent'] as num) / 100).toDouble()),
                                    const SizedBox(height: 4),
                                    Text(c['progress']['completed'] == true ? l.courseCompleted : l.courseProgress(c['progress']['done'] as int, c['progress']['total'] as int)),
                                  ]),
                            onTap: c['locked'] == true ? null : () => context.push('/courses/${c['id']}').then((_) => ref.invalidate(provider)),
                          ),
                        ),
                    ]),
                  ),
          ),
    );
  }
}

/// Курс: розділи й уроки з позначками «пройдено» та кнопка «Продовжити».
class CourseScreen extends ConsumerWidget {
  const CourseScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref.watch(courseProvider(id)).when(
          loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
          error: (e, _) => Scaffold(
            appBar: AppBar(),
            body: e is ApiException && e.status == 403
                ? Center(child: Text(_lockText(l, e.code), key: const Key('course-locked')))
                : RetryView(error: e, onRetry: () => ref.invalidate(courseProvider(id))),
          ),
          data: (c) {
            final resume = c['resume_lesson_id'] as int?;
            final credit = c['hours_credit'];
            return Scaffold(
              appBar: AppBar(title: Text(c['title'] as String)),
              body: ListView(padding: const EdgeInsets.all(16), children: [
                if (c['description'] != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(c['description'] as String)),
                LinearProgressIndicator(value: ((c['progress']['percent'] as num) / 100).toDouble()),
                const SizedBox(height: 4),
                Text(c['progress']['completed'] == true ? l.courseCompleted : l.courseProgress(c['progress']['done'] as int, c['progress']['total'] as int)),
                if (credit != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.courseHoursCredit('$credit'))),
                if (resume != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: FilledButton(key: const Key('course-continue'), onPressed: () => context.push('/courses/$id/lessons/$resume').then((_) => ref.invalidate(courseProvider(id))), child: Text(l.courseContinue)),
                  ),
                for (final m in (c['modules'] as List).cast<Map>()) ...[
                  Padding(padding: const EdgeInsets.only(top: 16, bottom: 4), child: Text(m['title'] as String, style: Theme.of(context).textTheme.titleMedium)),
                  for (final x in (m['lessons'] as List).cast<Map>())
                    ListTile(
                      key: Key('lesson:${x['id']}'),
                      leading: Icon(x['done'] == true ? Icons.check_circle : Icons.radio_button_unchecked, color: x['done'] == true ? EecoColors.green : Theme.of(context).colorScheme.outline),
                      title: Text(x['title'] as String),
                      subtitle: Text([_typeLabel(l, x['type'] as String), if (x['duration_min'] != null) l.courseMinutes(x['duration_min'] as int)].join(' · ')),
                      onTap: () => context.push('/courses/$id/lessons/${x['id']}').then((_) => ref.invalidate(courseProvider(id))),
                    ),
                ],
              ]),
            );
          },
        );
  }
}

String _typeLabel(AppLocalizations l, String t) => switch (t) { 'video' => l.lessonTypeVideo, 'file' => l.lessonTypeFile, _ => l.lessonTypeText };

/// Урок: текст, відео (посилання відкривається назовні, файл бібліотеки — захищеним переглядачем) і позначка «пройдено».
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.courseId, required this.lessonId});
  final int courseId, lessonId;
  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  bool? _done;
  bool _busy = false;

  Future<void> _set(bool done) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final sent = await ref.read(apiProvider).sendOrQueue('PUT', '/courses/${widget.courseId}/lessons/${widget.lessonId}/progress', body: {'completed': done});
      if (mounted) setState(() => _done = done);
      if (!sent && mounted) showQueued(context);
    } on ApiException {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.courseSaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final key = (course: widget.courseId, lesson: widget.lessonId);
    return ref.watch(lessonProvider(key)).when(
          loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
          error: (e, _) => Scaffold(appBar: AppBar(), body: RetryView(error: e, onRetry: () => ref.invalidate(lessonProvider(key)))),
          data: (x) {
            final done = _done ?? x['done'] == true;
            final video = x['video'] as Map?;
            final material = x['material'] as Map?;
            final body = x['body'] as String?;
            return Scaffold(
              appBar: AppBar(title: Text(x['title'] as String)),
              body: ListView(padding: const EdgeInsets.all(16), children: [
                if (video != null && video['source'] == 'link')
                  OutlinedButton.icon(
                    key: const Key('lesson-open-video'),
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(l.lessonOpenVideo),
                    onPressed: () => ref.read(urlOpenerProvider)(Uri.parse(video['url'] as String)),
                  ),
                if (material != null)
                  OutlinedButton.icon(
                    key: const Key('lesson-open-material'),
                    icon: Icon(x['type'] == 'video' ? Icons.play_circle_outline : Icons.description_outlined),
                    label: Text(x['type'] == 'video' ? l.lessonOpenVideo : l.lessonOpenFile),
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MaterialViewer(material: Map<String, dynamic>.from(material)))),
                  ),
                if (body != null) Padding(padding: const EdgeInsets.only(top: 16), child: MiniMarkdown(body)),
                const SizedBox(height: 24),
                if (done)
                  OutlinedButton.icon(key: const Key('lesson-undo'), icon: const Icon(Icons.check_circle, color: EecoColors.green), label: Text(l.lessonDone), onPressed: _busy ? null : () => _set(false))
                else
                  FilledButton(key: const Key('lesson-complete'), onPressed: _busy ? null : () => _set(true), child: Text(l.lessonMarkDone)),
              ]),
            );
          },
        );
  }
}
